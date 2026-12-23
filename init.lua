-- Requires Neovim 0.13 or newer.
if vim.fn.has("nvim-0.13") == 0 then
	vim.api.nvim_echo({ { "This config requires Neovim >= 0.13", "ErrorMsg" } }, true, {})
	return
end

vim.loader.enable()

require("options")
require("keymaps")
require("autocmds")
require("treesitter")
require("plugins")
require("lsp")
