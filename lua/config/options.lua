vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.have_nerd_font = true
vim.g.no_plugin_maps = true
vim.g.tex_flavor = "latex"

-- Disable unused remote-plugin providers (avoids ~100ms provider probing on Python/Ruby/Node files).
for _, provider in ipairs({ "node", "perl", "python3", "ruby" }) do
	vim.g["loaded_" .. provider .. "_provider"] = 0
end

local opt = vim.opt

-- Appearance & UI
opt.background = "dark"
opt.termguicolors = true
opt.cursorline = true
opt.cursorlineopt = "number"
opt.number = true
opt.relativenumber = false
opt.signcolumn = "yes"
opt.fillchars = { eob = " ", diff = "\u{2591}" }
opt.list = false
opt.wrap = false
opt.smoothscroll = true
opt.conceallevel = 0
opt.pumblend = 20
opt.winborder = "rounded"
opt.ruler = false
opt.scrolloff = 0
opt.sidescrolloff = 8
opt.title = false

-- Statusline / cmdline (managed by lualine + noice)
opt.laststatus = 3
opt.statusline = " "
opt.cmdheight = 0
opt.showcmd = false
opt.showmode = false

-- Splits & indentation
opt.splitbelow = true
opt.splitright = true
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.smartindent = true

-- Search
opt.hlsearch = true
opt.ignorecase = true
opt.smartcase = true

-- Files, undo & sessions
opt.confirm = true
opt.undofile = true
opt.undolevels = 1000
opt.backup = false
opt.writebackup = false
opt.swapfile = false
opt.autoread = true
opt.fixeol = false
opt.viewoptions = "folds,cursor"
opt.sessionoptions = "blank,buffers,curdir,help,tabpages,winsize,terminal"
opt.shada = "'100,<50,s10,h"

-- Folding (foldexpr set per window by treesitter / LSP)
opt.foldmethod = "expr"
opt.foldexpr = "0"
opt.foldenable = true
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldcolumn = "0"
opt.foldtext = ""
opt.foldnestmax = 4

-- Input & completion
opt.completeopt = { "menu", "menuone", "noselect" }
opt.shortmess:append("a")
opt.timeoutlen = 400
opt.updatetime = 200
opt.mouse = "a"
opt.spell = false
opt.iskeyword = "@,48-57,_,192-255,-"

vim.schedule(function()
	opt.clipboard = "unnamedplus"
end)

vim.cmd.colorscheme("catppuccin")
