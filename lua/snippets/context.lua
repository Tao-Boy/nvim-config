local api = vim.api
local M = {}

-- The parser may be absent, or the closing math delimiter may not exist yet.
-- Cache delimiter state at line starts. An edit invalidates only its suffix.
local function scan(line, state, ft)
	local fence = line:match("^%s*(```+)") or (ft == "markdown" and line:match("^%s*(~~~+)"))
	if state:match("^[`~]") then
		return fence and fence:sub(1, 1) == state:sub(1, 1) and #fence >= #state and "" or state
	elseif fence then
		return fence
	end
	local i, code = 1, nil
	while true do
		local pos = line:find("[\\$`]", i)
		if not pos then
			return state
		end
		local ch = line:sub(pos, pos)
		i = pos + 1
		if ch == "\\" then
			i = i + 1
		elseif ch == "`" then
			local run = line:match("^`+", pos)
			if not code then
				code = run
			elseif code == run then
				code = nil
			end
			i = pos + #run
		elseif not code then
			local delimiter = ft == "markdown" and line:sub(pos, i) == "$$" and "$$" or "$"
			if state == delimiter then
				state = ""
			elseif state == "" then
				state = delimiter
			end
			i = pos + #delimiter
		end
	end
end

local function dollar_math(ctx, row, col)
	if not ctx.lines then
		ctx.lines, ctx.valid = { [0] = "" }, 0
		api.nvim_buf_attach(ctx.buf, false, {
			on_lines = function(_, _, _, first)
				if ctx.detached then
					return true
				end
				ctx.valid = math.min(ctx.valid, first)
			end,
			on_reload = function()
				ctx.valid = 0
			end,
			on_detach = function()
				ctx.lines = nil
			end,
		})
	end
	while ctx.valid < row do
		local lines = api.nvim_buf_get_lines(ctx.buf, ctx.valid, math.min(row, ctx.valid + 256), false)
		for _, line in ipairs(lines) do
			local next_state = scan(line, ctx.lines[ctx.valid], ctx.ft)
			ctx.valid = ctx.valid + 1
			-- An unfinished inline Markdown span ends with the line. Display
			-- math and Typst math may carry their delimiters across lines.
			ctx.lines[ctx.valid] = ctx.ft == "markdown" and next_state == "$" and "" or next_state
		end
	end
	local prefix = api.nvim_buf_get_text(ctx.buf, row, 0, row, col, {})[1]
	return scan(prefix, ctx.lines[row], ctx.ft):sub(1, 1) == "$"
end

local function in_math(ctx, row, col)
	if ctx.ft == "tex" then
		return vim.fn["vimtex#syntax#in_mathzone"]() == 1
	end
	local parser = vim.treesitter.get_parser(ctx.buf, nil, { error = false })
	if parser and col > 0 then
		parser:parse({ row, row + 1 })
		local node = vim.treesitter.get_node({ bufnr = ctx.buf, pos = { row, col - 1 }, ignore_injections = false })
		while node do
			local kind = node:type()
			if kind == "math" or kind == "latex_block" or kind == "latex_span" then
				return true
			end
			if
				kind == "code_span"
				or kind == "fenced_code_block"
				or kind == "raw_blck"
				or kind == "raw_span"
				or kind == "string"
				or kind == "comment"
			then
				return false
			end
			node = node:parent()
		end
	end
	return dollar_math(ctx, row, col)
end

function M.filter(ctx, row, col, offset)
	local mathzone, indentation
	return function(scope, start)
		if scope == "any" then
			return true
		end
		if scope:find("line", 1, true) then
			if not indentation then
				indentation = #(api.nvim_get_current_line():match("^[ \t]*"))
			end
			if offset + start - 1 > indentation then
				return false
			end
			if scope == "line" then
				return true
			end
			if scope == "item_line" then
				local inside = vim.fn["vimtex#env#is_inside"]
				return inside("itemize")[1] > 0 or inside("enumerate")[1] > 0
			end
		end
		if mathzone == nil then
			mathzone = in_math(ctx, row, col)
		end
		if scope == "math" then
			return mathzone
		end
		return not mathzone
	end
end

return M
