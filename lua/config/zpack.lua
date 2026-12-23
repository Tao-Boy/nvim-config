local github = require("utils.github")

-- zpack itself is bootstrapped through Neovim's native package manager. Every
-- other GitHub source is declared in lua/plugins and uses the same proxy.
vim.pack.add({ github.source("zuqini/zpack.nvim") }, { confirm = false })

require("zpack").setup({
	defaults = { confirm = false },
	performance = { vim_loader = true },
})

-- Rebuild any grammar whose parser is missing, including an existing checkout from an older setup.
require("config.treesitter").build_all()
