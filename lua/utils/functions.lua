local M = {}

function M.in_tex_env(env)
	if vim.fn.exists("*vimtex#env#is_inside") == 0 then
		return false
	end
	local pos = vim.fn["vimtex#env#is_inside"](env)
	return pos[1] ~= 0 or pos[2] ~= 0
end

function M.in_tex_mathzone()
	if vim.fn.exists("*vimtex#syntax#in_mathzone") == 0 then
		return false
	end
	return vim.fn["vimtex#syntax#in_mathzone"]() == 1
end

function M.in_tex_text()
	return not M.in_tex_mathzone()
end

function M.in_tex_item()
	return M.in_tex_env("itemize") or M.in_tex_env("enumerate")
end

return M
