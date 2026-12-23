local n, x, i, t = { "n" }, { "x" }, { "i" }, { "t" }
local ni = { "n", "i" }

local keymaps = {
	-- Editing & navigation
	{ "<A-l>", "<Right>", mode = i, desc = "Move cursor right in insert mode" },
	{ "<A-h>", "<Left>", mode = i, desc = "Move cursor left in insert mode" },
	{ "j", function() return vim.v.count == 0 and "gj" or "j" end, mode = { "n", "x" }, expr = true, desc = "Move down by display line" },
	{ "k", function() return vim.v.count == 0 and "gk" or "k" end, mode = { "n", "x" }, expr = true, desc = "Move up by display line" },
	{ "n", "nzzzv", mode = n, desc = "Center next search result" },
	{ "N", "Nzzzv", mode = n, desc = "Center previous search result" },
	{ "<Esc>", "<Cmd>nohlsearch<CR>", mode = n, desc = "Clear search highlights" },
	-- Use Visual mode (x) rather than Visual+Select (v) so typing J/K in LuaSnip placeholders still works
	{ "K", ":m '<-2<CR>gv=gv", mode = x, desc = "Move selected lines up" },
	{ "J", ":m '>+1<CR>gv=gv", mode = x, desc = "Move selected lines down" },
	{ "<Tab>", "za", mode = n, desc = "Toggle code fold" },
	{ "<C-i>", "<C-i>", mode = n, desc = "Jump to newer position in jump list" },
	{ "<C-a>", "<Cmd>normal! gg0vG$<CR>", mode = ni, desc = "Select entire buffer" },
	{ "<C-s>", "<Cmd>write<CR>", mode = ni, desc = "Save file" },
	{ "<Esc><Esc>", "<C-\\><C-n>", mode = t, desc = "Exit terminal mode" },

	-- Windows (normal mode only: avoids Insert-mode <C-w> word deletion and LuaSnip <C-h> conflict)
	{ "<C-h>", "<C-w>h", mode = n, desc = "Move to left window" },
	{ "<C-j>", "<C-w>j", mode = n, desc = "Move to bottom window" },
	{ "<C-k>", "<C-w>k", mode = n, desc = "Move to top window" },
	{ "<C-l>", "<C-w>l", mode = n, desc = "Move to right window" },
	{ "<leader><S-Up>", "<Cmd>resize +5<CR>", mode = n, desc = "Increase window height" },
	{ "<leader><S-Down>", "<Cmd>resize -5<CR>", mode = n, desc = "Decrease window height" },
	{ "<leader><S-Left>", "<Cmd>vertical resize -5<CR>", mode = n, desc = "Decrease window width" },
	{ "<leader><S-Right>", "<Cmd>vertical resize +5<CR>", mode = n, desc = "Increase window width" },
	{ "zo", "<C-w>o", mode = n, desc = "Close all other windows" },
	{ "zs", "<C-w>s", mode = n, desc = "Split window horizontally" },
	{ "zc", "<C-w>c", mode = n, desc = "Close current window" },
	{ "zv", "<C-w>v", mode = n, desc = "Split window vertically" },

	-- Buffers
	{ "<S-h>", "<Cmd>bprevious<CR>", mode = n, desc = "Prev buffer" },
	{ "<S-l>", "<Cmd>bnext<CR>", mode = n, desc = "Next buffer" },
	{ "<leader>bd", "<Cmd>bdelete<CR>", mode = n, desc = "Delete current buffer" },

	-- Built-in tools
	{ "<leader>u", "<Cmd>packadd nvim.undotree | Undotree<CR>", mode = n, desc = "Undo tree" },
}

for _, map in ipairs(keymaps) do
	vim.keymap.set(map.mode, map[1], map[2], {
		expr = map.expr,
		silent = map.silent ~= false,
		desc = map.desc,
	})
end
