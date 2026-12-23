-- Requires Neovim 0.13 or newer.
if vim.fn.has("nvim-0.13") == 0 then
	vim.api.nvim_echo({ { "This config requires Neovim >= 0.13", "ErrorMsg" } }, true, {})
	return
end

vim.loader.enable()

require("config.options")
require("config.highlights")
require("config.autocmds")
require("config.keymaps")
require("config.treesitter")
require("config.lazy")

-- Defer LSP & diagnostics until the first real file buffer is drawn.
vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile", "FileType" }, {
	group = vim.api.nvim_create_augroup("user.lsp.boot", { clear = true }),
	callback = function(ev)
		if vim.bo[ev.buf].buftype ~= "" then
			return
		end
		vim.schedule(function()
			require("config.lsp")
		end)
		return true
	end,
})
