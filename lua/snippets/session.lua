local api = vim.api
local ns = api.nvim_create_namespace("user.snippets")
local stacks = {}
local M = {}

local function range(buf, mark)
	local p = api.nvim_buf_get_extmark_by_id(buf, ns, mark, { details = true })
	if p[3] and not p[3].invalid then
		return { p[1], p[2], p[3].end_row, p[3].end_col }
	end
end

local function mark(buf, r, opts)
	opts.end_row, opts.end_col = r[3], r[4]
	return api.nvim_buf_set_extmark(buf, ns, r[1], r[2], opts)
end

local function content(buf, r)
	return table.concat(api.nvim_buf_get_text(buf, r[1], r[2], r[3], r[4], {}), "\n")
end

local function pop(buf)
	local stack = stacks[buf]
	local s = table.remove(stack)
	api.nvim_buf_del_extmark(buf, ns, s.region)
	for _, f in ipairs(s.fields) do
		api.nvim_buf_del_extmark(buf, ns, f.mark)
	end
	if #stack == 0 then
		stacks[buf] = nil
	end
end

function M.clear(buf)
	stacks[buf] = nil
	api.nvim_buf_clear_namespace(buf, ns, 0, -1)
end

-- Discard sessions the cursor has left, revealing an enclosing field if any.
local function current(buf)
	local stack = stacks[buf]
	if not stack then
		return
	end
	local pos = api.nvim_win_get_cursor(0)
	local row, col = pos[1] - 1, pos[2]
	while #stack > 0 do
		local s = stack[#stack]
		local r = range(buf, s.order[s.index].mark)
		if
			r
			and range(buf, s.region)
			and (row > r[1] or row == r[1] and col >= r[2])
			and (row < r[3] or row == r[3] and col <= r[4])
		then
			return s
		end
		pop(buf)
	end
end

local function select_range(r)
	local row, col, erow, ecol = unpack(r)
	if row == erow and col == ecol and vim.fn.mode() == "i" then
		api.nvim_win_set_cursor(0, { row + 1, col })
		return
	end
	local keys = "<Esc>" .. ("<Cmd>call cursor(%d,%d)<CR>"):format(row + 1, col + 1)
	if row == erow and col == ecol then
		local line = api.nvim_buf_get_lines(0, row, row + 1, false)[1]
		keys = keys .. (col >= #line and "A" or "i")
	else
		keys = keys .. ("v<Cmd>call cursor(%d,%d)<CR>"):format(erow + 1, ecol)
		if vim.o.selection == "exclusive" then
			keys = keys .. "l"
		end
		keys = keys .. "o<C-g>"
	end
	api.nvim_feedkeys(vim.keycode(keys), "ni", false)
end

local function activate(buf, s, index)
	s.index = index
	local dest = s.order[index]
	for _, f in ipairs(s.fields) do
		local r = range(buf, f.mark)
		local after = f.id == 0 or f.id > dest.id
		f.mark = mark(buf, r, {
			id = f.mark,
			right_gravity = not f.mirror and f ~= dest and after,
			end_right_gravity = f == dest or f.mirror or after,
			hl_group = f.id ~= 0 and "SnippetTabstop" or nil,
		})
	end
	local r = range(buf, dest.mark)
	if dest.id == 0 then
		pop(buf)
	end
	select_range(r)
end

-- The innermost field is updated first so parent mirrors see the result too.
function M.sync(buf)
	local stack = stacks[buf]
	if not stack then
		return
	end
	for n = #stack, 1, -1 do
		local s = stack[n]
		local f = s.order[s.index]
		if f.mirrors and range(buf, s.region) then
			local value = content(buf, range(buf, f.mark))
			for _, mirror in ipairs(f.mirrors) do
				local r = range(buf, mirror.mark)
				if content(buf, r) ~= value then
					vim.cmd("silent! undojoin")
					api.nvim_buf_set_text(buf, r[1], r[2], r[3], r[4], vim.split(value, "\n", { plain = true }))
				end
			end
		end
	end
end

local function insert(buf, bounds, body, captures, variant, saved)
	local sr, sc, er, ec = unpack(bounds)
	local text = type(body) == "table" and body[variant] or body
	if not text:find("[$%%\n]") then
		vim.cmd("silent! undojoin")
		api.nvim_buf_set_text(buf, sr, sc, er, ec, { text })
		api.nvim_win_set_cursor(0, { sr + 1, sc + #text })
		return
	end
	local indent = text:find("\n", 1, true) and api.nvim_get_current_line():match("^[ \t]*") or ""
	local lines, fields = require("snippets.template").render(text, captures, saved[variant] or {}, indent)
	vim.cmd("silent! undojoin")
	api.nvim_buf_set_text(buf, sr, sc, er, ec, lines)
	local lastrow = sr + #lines - 1
	local lastcol = (#lines == 1 and sc or 0) + #lines[#lines]
	if #fields == 0 then
		api.nvim_win_set_cursor(0, { lastrow + 1, lastcol })
		return
	end
	local s = { body = body, variant = variant, saved = saved, fields = fields, order = {}, captures = captures }
	local primary = {}
	for _, f in ipairs(fields) do
		local r = { sr + f[1], f[2] + (f[1] == 0 and sc or 0), sr + f[3], f[4] + (f[3] == 0 and sc or 0) }
		f.mark = mark(buf, r, {})
		local first = primary[f.id]
		if first then
			f.mirror = true
			first.mirrors = first.mirrors or {}
			table.insert(first.mirrors, f)
		else
			primary[f.id] = f
			if f.id ~= 0 then
				table.insert(s.order, f)
			end
		end
	end
	table.sort(s.order, function(a, b)
		return a.id < b.id
	end)
	if not primary[0] then
		primary[0] = { id = 0, mark = mark(buf, { lastrow, lastcol, lastrow, lastcol }, {}) }
		table.insert(fields, primary[0])
	end
	table.insert(s.order, primary[0])
	s.in_native = vim.snippet.active()
	s.region = mark(buf, { sr, sc, lastrow, lastcol }, {
		right_gravity = false,
		end_right_gravity = true,
		invalidate = true,
		undo_restore = false,
	})
	stacks[buf] = stacks[buf] or {}
	table.insert(stacks[buf], s)
	activate(buf, s, 1)
end

function M.expand(buf, bounds, body, captures)
	current(buf)
	insert(buf, bounds, body, captures, 1, {})
end

function M.active(direction)
	local s = current(api.nvim_get_current_buf())
	return s ~= nil
		and (s.in_native or not vim.snippet.active())
		and (not direction or s.order[s.index + direction] ~= nil)
end

function M.jump(direction)
	local buf = api.nvim_get_current_buf()
	local s = current(buf)
	if s and s.order[s.index + direction] then
		M.sync(buf)
		activate(buf, s, s.index + direction)
	end
end

function M.has_choice()
	local s = current(api.nvim_get_current_buf())
	return s and type(s.body) == "table"
end

function M.cycle()
	local buf = api.nvim_get_current_buf()
	local s = current(buf)
	if not s or type(s.body) ~= "table" then
		return
	end
	local values = {}
	for _, f in ipairs(s.order) do
		values[f.id] = content(buf, range(buf, f.mark))
	end
	s.saved[s.variant] = values
	local bounds = range(buf, s.region)
	pop(buf)
	insert(buf, bounds, s.body, s.captures, s.variant % #s.body + 1, s.saved)
end

return M
