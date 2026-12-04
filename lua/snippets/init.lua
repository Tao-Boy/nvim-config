local api = vim.api
local matcher = require("snippets.matcher")
local context = require("snippets.context")
local session = require("snippets.session")
local attached = {}
local group = api.nvim_create_augroup("user.snippets", { clear = true })
local expand_key = vim.keycode("<Cmd>lua require('snippets').expand_pending()<CR>")
local M = {}

local function on_char(ctx)
	local char = vim.v.char
	local bucket = ctx.index[char]
	if not bucket or vim.o.paste then
		return
	end
	local cursor = api.nvim_win_get_cursor(0)
	local row, col = cursor[1] - 1, cursor[2]
	-- Include one extra byte for the trigger's left word boundary.
	local offset = math.max(0, col - bucket.width)
	local before = api.nvim_buf_get_text(ctx.buf, row, offset, row, col, {})[1]
	local input = before .. char
	local rule, first, captures = matcher.match(bucket, input, context.filter(ctx, row, col, offset))
	if not rule then
		return
	end
	ctx.pending = { row = row, col = offset + first - 1, text = input:sub(first), rule = rule, captures = captures }
	-- InsertCharPre holds textlock. Prepend a command after this character
	-- and before the next queued key, including when replaying fast input.
	api.nvim_feedkeys(expand_key, "ni", false)
end

function M.expand_pending()
	local buf = api.nvim_get_current_buf()
	local ctx = attached[buf]
	local p = ctx and ctx.pending
	if not p then
		return
	end
	ctx.pending = nil
	local pos = api.nvim_win_get_cursor(0)
	if pos[1] ~= p.row + 1 or pos[2] ~= p.col + #p.text then
		return
	end
	if api.nvim_buf_get_text(buf, p.row, p.col, p.row, pos[2], {})[1] ~= p.text then
		return
	end
	session.expand(buf, { p.row, p.col, p.row, pos[2] }, p.rule[2], p.captures)
end

function M.attach(buf, ft)
	if attached[buf] then
		if attached[buf].ft == ft then
			return
		end
		attached[buf].detached = true
		attached[buf] = nil
		api.nvim_clear_autocmds({ group = group, buffer = buf })
		for _, key in ipairs({ "<C-h>", "<Tab>", "<S-Tab>" }) do
			vim.keymap.del({ "i", "s" }, key, { buffer = buf })
		end
		session.clear(buf)
	end
	if not ft then
		return
	end
	local ctx = { buf = buf, ft = ft, index = matcher.index(ft) }
	attached[buf] = ctx
	local function on(events, fn)
		api.nvim_create_autocmd(events, { group = group, buffer = buf, callback = fn })
	end
	on("InsertCharPre", function()
		on_char(ctx)
	end)
	on({ "TextChangedI", "TextChangedP" }, function()
		session.sync(buf)
	end)
	on("BufLeave", function()
		ctx.pending = nil
		session.clear(buf)
	end)
	on("ModeChanged", function(ev)
		if ev.match == "i:n" or ev.match == "s:n" then
			session.sync(buf)
			vim.schedule(function()
				if attached[buf] == ctx and api.nvim_get_current_buf() == buf and vim.fn.mode() == "n" then
					session.clear(buf)
				end
			end)
		end
	end)
	on("BufWipeout", function()
		ctx.detached = true
		attached[buf] = nil
		session.clear(buf)
	end)
	-- Keep field navigation available even while blink's matcher is downloading.
	for key, direction in pairs({ ["<Tab>"] = 1, ["<S-Tab>"] = -1 }) do
		vim.keymap.set({ "i", "s" }, key, function()
			if session.active(direction) then
				return ("<Cmd>lua require('snippets.session').jump(%d)<CR>"):format(direction)
			end
			if vim.snippet.active({ direction = direction }) then
				return ("<Cmd>lua vim.snippet.jump(%d)<CR>"):format(direction)
			end
			return key
		end, { buffer = buf, expr = true, silent = true, desc = "Jump to snippet field" })
	end
	vim.keymap.set({ "i", "s" }, "<C-h>", function()
		return session.has_choice() and "<Cmd>lua require('snippets.session').cycle()<CR>" or "<C-h>"
	end, { buffer = buf, expr = true, silent = true, desc = "Cycle snippet variant" })
end

return M
