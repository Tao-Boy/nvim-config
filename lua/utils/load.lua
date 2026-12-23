-- Small helpers for one-shot and post-startup callbacks.
local M = {}
local group = vim.api.nvim_create_augroup("user.load", { clear = true })

---@param events string|string[]
---@param fn fun(ev: vim.api.keyset.create_autocmd.callback_args)
---@param pattern? string|string[]
---@param cond? fun(ev: vim.api.keyset.create_autocmd.callback_args): boolean
function M.on(events, fn, pattern, cond)
	local done = false
	vim.api.nvim_create_autocmd(events, {
		group = group,
		pattern = pattern,
		callback = function(ev)
			if done then
				return true
			end
			if cond and not cond(ev) then
				return
			end
			done = true
			fn(ev)
			return true
		end,
	})
end

---@param fn fun()
function M.later(fn)
	if vim.v.vim_did_enter == 1 then
		return vim.schedule(fn)
	end
	M.on("VimEnter", function()
		vim.schedule(fn)
	end)
end

return M
