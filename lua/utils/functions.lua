local M = {}

local function odd_dollars_before_cursor()
	local line = vim.api.nvim_get_current_line()
	local col = vim.api.nvim_win_get_cursor(0)[2] + 1
	local _, dollars = line:sub(1, col):gsub("%$", "")
	return dollars % 2 == 1
end

function M.in_tex_env(env)
	local pos = vim.fn["vimtex#env#is_inside"](env)
	return pos[1] ~= 0 or pos[2] ~= 0
end

function M.in_tex_mathzone()
	return vim.fn["vimtex#syntax#in_mathzone"]() == 1
end

function M.in_tex_text()
	return not M.in_tex_mathzone()
end

function M.in_tex_item()
	return M.in_tex_env("itemize") or M.in_tex_env("enumerate")
end

function M.in_md_mathzone()
	local math_types = { latex_span = true, latex_block = true }
	local ok, node = pcall(vim.treesitter.get_node, { ignore_injections = false })
	if ok and node then
		while node do
			if math_types[node:type()] then
				return true
			end
			node = node:parent()
		end
		return false
	end
	return odd_dollars_before_cursor()
end

function M.in_md_text()
	return not M.in_md_mathzone()
end

return M
