vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.have_nerd_font = true
vim.g.no_plugin_maps = true
vim.g.tex_flavor = "latex"

-- Disable unused remote-plugin providers and built-in plugins.
for _, provider in ipairs({ "node", "perl", "python3", "ruby" }) do
	vim.g["loaded_" .. provider .. "_provider"] = 0
end
for _, plugin in ipairs({
	"2html_plugin",
	"gzip",
	"matchit",
	"netrw",
	"netrwPlugin",
	"rplugin",
	"tar",
	"tarPlugin",
	"tohtml",
	"tutor",
	"zip",
	"zipPlugin",
}) do
	vim.g["loaded_" .. plugin] = 1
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

-- Statusline, tabline & cmdline
opt.laststatus = 3
opt.statusline = " "
opt.tabline = " "
opt.showtabline = 2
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

-- Transparent backgrounds and custom highlights, re-applied after every :colorscheme.
local set_hl = vim.api.nvim_set_hl
local rainbow = {
	RainbowRed = "#E06C75",
	RainbowYellow = "#E5C07B",
	RainbowBlue = "#61AFEF",
	RainbowOrange = "#D19A66",
	RainbowGreen = "#98C379",
	RainbowViolet = "#C678DD",
	RainbowCyan = "#56B6C2",
}
local transparent_groups = {
	"Normal",
	"NormalFloat",
	"FloatBorder",
	"Pmenu",
	"StatusLine",
	"TabLineFill",
	"SignColumn",
	"CursorLine",
	"WinBar",
	"WinBarNC",
}

local function apply_highlights()
	for name, fg in pairs(rainbow) do
		set_hl(0, name, { fg = fg })
	end
	set_hl(0, "WinSeparator", { fg = "#878787" })
	for _, group in ipairs(transparent_groups) do
		local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
		hl.bg, hl.ctermbg = nil, nil
		set_hl(0, group, hl)
	end
	set_hl(0, "StatusLineNC", { link = "StatusLine" })
	set_hl(0, "StatusLineTerm", { link = "StatusLine" })
	set_hl(0, "StatusLineTermNC", { link = "StatusLine" })
	set_hl(0, "CursorLineNr", { fg = "#ff9e64", bold = true })
	set_hl(0, "FoldColumn", { fg = "#ffffff", bg = "NONE", bold = true })
end

vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("user.highlights", { clear = true }),
	callback = apply_highlights,
})

if not pcall(vim.cmd.colorscheme, "catppuccin") then
	apply_highlights()
end
