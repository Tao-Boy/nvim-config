local treesitter = require("treesitter")

-- GitHub mirror proxy (override with NVIM_GITHUB_PROXY; set 0/false/direct/none to bypass).
local default_proxy = "https://v4.gh-proxy.org/github.com/"
local function gh_prefix()
	local env = vim.env.NVIM_GITHUB_PROXY
	if not env or env == "" then
		return default_proxy
	end
	if env == "0" or env == "false" or env == "direct" or env == "none" then
		return "https://github.com/"
	end
	return env:sub(-1) == "/" and env or (env .. "/")
end

local function gh(repo)
	return gh_prefix() .. repo
end

local function proxy_url(url)
	return (url:gsub("^https://github%.com/", gh_prefix(), 1))
end

local function map(mode, lhs, rhs, desc)
	vim.keymap.set(mode, lhs, rhs, { silent = true, desc = desc })
end

-- Run plugin build hooks on install/update (must be registered before vim.pack.add).
vim.api.nvim_create_autocmd("PackChanged", {
	group = vim.api.nvim_create_augroup("user.pack", { clear = true }),
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if name == "nvim-treesitter" and (kind == "install" or kind == "update") then
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			vim.cmd("TSUpdate")
		end
	end,
})

vim.pack.add({
	-- Dependencies
	gh("MunifTanjim/nui.nvim"),
	gh("nvim-tree/nvim-web-devicons"),

	-- UI
	gh("folke/snacks.nvim"),
	gh("folke/persistence.nvim"),
	gh("folke/noice.nvim"),
	gh("folke/which-key.nvim"),
	gh("nvim-lualine/lualine.nvim"),
	gh("akinsho/bufferline.nvim"),
	gh("Bekaboo/dropbar.nvim"),

	-- Coding
	{ src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
	gh("L3MON4D3/LuaSnip"),
	{ src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") },
	gh("stevearc/conform.nvim"),
	gh("lervag/vimtex"),

	-- Editor
	gh("folke/flash.nvim"),
	gh("stevearc/oil.nvim"),
	gh("hedyhli/outline.nvim"),
	gh("akinsho/toggleterm.nvim"),
	gh("windwp/nvim-autopairs"),
})

--------------------------------------------------------------------------------
-- UI
--------------------------------------------------------------------------------

local Snacks = require("snacks")
Snacks.setup({
	bigfile = { enabled = true },
	quickfile = { enabled = true },
	notifier = { enabled = true },
	input = { enabled = true },
	toggle = { enabled = true },
	picker = { layout = { cycle = true, preset = "default" } },
	indent = {
		scope = {
			char = "┃",
			hl = {
				"RainbowRed",
				"RainbowYellow",
				"RainbowBlue",
				"RainbowOrange",
				"RainbowGreen",
				"RainbowViolet",
				"RainbowCyan",
			},
		},
	},
	dashboard = {
		preset = {
			header = [[
⣇⣿⠘⣿⣿⣿⡿⡿⣟⣟⢟⢟⢝⠵⡝⣿⡿⢂⣼⣿⣷⣌⠩⡫⡻⣝⠹⢿⣿⣷
⡆⣿⣆⠱⣝⡵⣝⢅⠙⣿⢕⢕⢕⢕⢝⣥⢒⠅⣿⣿⣿⡿⣳⣌⠪⡪⣡⢑⢝⣇
⡆⣿⣿⣦⠹⣳⣳⣕⢅⠈⢗⢕⢕⢕⢕⢕⢈⢆⠟⠋⠉⠁⠉⠉⠁⠈⠼⢐⢕⢽
⡆⢰⣶⣶⣦⣝⢝⢕⢕⠅⡆⢕⢕⢕⢕⢕⣴⠏⣠⡶⠛⡉⡉⡛⢶⣦⡀⠐⣕⢕
⡝⡄⢻⢟⣿⣿⣷⣕⣕⣅⣿⣔⣕⣵⣵⣿⣿⢠⣿⢠⣮⡈⣌⠨⠅⠹⣷⡀⢱⢕
⡝⡵⠟⠈⢀⣀⣀⡀⠉⢿⣿⣿⣿⣿⣿⣿⣿⣼⣿⢈⡋⠴⢿⡟⣡⡇⣿⡇⡀⢕
⡝⠁⣠⣾⠟⡉⡉⡉⠻⣦⣻⣿⣿⣿⣿⣿⣿⣿⣿⣧⠸⣿⣦⣥⣿⡇⡿⣰⢗⢄
⠁⢰⣿⡏⣴⣌⠈⣌⠡⠈⢻⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣬⣉⣉⣁⣄⢖⢕⢕⢕
⡀⢻⣿⡇⢙⠁⠴⢿⡟⣡⡆⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⣵⣵⣿
⡻⣄⣻⣿⣌⠘⢿⣷⣥⣿⠇⣿⣿⣿⣿⣿⣿⠛⠻⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
⣷⢄⠻⣿⣟⠿⠦⠍⠉⣡⣾⣿⣿⣿⣿⣿⣿⢸⣿⣦⠙⣿⣿⣿⣿⣿⣿⣿⣿⠟
⡕⡑⣑⣈⣻⢗⢟⢞⢝⣻⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠿⠛⢉⡠⡲⡫⡪⡪⡣
⡝⡵⡈⢟⢕⢕⢕⢕⣵⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
⡝⡵⡕⡀⠑⠳⠿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠿⠛⢉⡠⡲⡫⡪⡪⡣]],
		},
		sections = {
			{ section = "header" },
			{ section = "keys", padding = 1 },
			{ section = "recent_files", title = "Recent Files", limit = 5, padding = 1, indent = 2 },
			{ section = "startup" },
		},
	},
})

map("n", "<leader>ff", function() Snacks.picker.files() end, "Find Files")
map("n", "<leader>fg", function() Snacks.picker.grep() end, "Grep")
map("n", "<leader>fb", function() Snacks.picker.buffers() end, "Buffers")
map("n", "<leader>fr", function() Snacks.picker.recent() end, "Recent")
map("n", "<leader>fd", function() Snacks.picker.diagnostics() end, "Diagnostics")
map("n", "<leader>fc", function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end, "Find Config File")
map({ "n", "x" }, "<leader>fw", function() Snacks.picker.grep_word({ live = true }) end, "Visual selection or word")

Snacks.toggle.diagnostics():map("<leader>td")
Snacks.toggle.inlay_hints():map("<leader>th")
Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>tw")
Snacks.toggle.option("relativenumber", { name = "Relative Number" }):map("<leader>tr")
Snacks.toggle({
	name = "Autoformat (Global)",
	get = function() return not vim.g.disable_autoformat end,
	set = function(state) vim.g.disable_autoformat = not state end,
}):map("<leader>tf")

local persistence = require("persistence")
persistence.setup()
map("n", "<leader>qs", function() persistence.load() end, "Restore Session")
map("n", "<leader>qS", function() persistence.select() end, "Select Session")
map("n", "<leader>ql", function() persistence.load({ last = true }) end, "Restore Last Session")
map("n", "<leader>qd", function() persistence.stop() end, "Don't Save Current Session")

require("noice").setup({
	lsp = {
		progress = { enabled = false },
		override = { ["vim.lsp.util.convert_input_to_markdown_lines"] = true },
	},
	presets = { bottom_search = true, command_palette = true, long_message_to_split = true },
	routes = {
		{
			filter = {
				event = "msg_show",
				any = {
					{ find = "%d+L, %d+B" },
					{ find = "; after #%d+" },
					{ find = "; before #%d+" },
				},
			},
			view = "mini",
		},
		{ filter = { event = "msg_show", kind = "progress" }, opts = { skip = true } },
	},
})

local wk = require("which-key")
wk.setup({
	show_help = false,
	preset = "helix",
	icons = { mappings = vim.g.have_nerd_font },
	win = { border = "rounded", title_pos = "center" },
	spec = {
		{ "<leader>b", group = "Buffer Operations" },
		{ "<leader>c", group = "Code Operations" },
		{ "<leader>f", group = "Find Operations" },
		{ "<leader>l", group = "Latex" },
		{ "<leader>q", group = "Session" },
		{ "<leader>t", group = "Toggle" },
	},
})
map("n", "<leader>?", function() wk.show({ global = false }) end, "Buffer Local Keymaps (which-key)")

local lualine_theme = require("lualine.themes.auto")
for _, mode in ipairs({ "insert", "normal", "visual", "command", "replace", "inactive", "terminal" }) do
	if lualine_theme[mode] and lualine_theme[mode].c then
		lualine_theme[mode].c.bg = "NONE"
	end
end
require("lualine").setup({
	options = {
		theme = lualine_theme,
		component_separators = "",
		section_separators = { left = "", right = "" },
		disabled_filetypes = { statusline = { "snacks_dashboard" } },
		globalstatus = true,
		refresh = {
			statusline = 1000,
			events = { "WinEnter", "BufEnter", "BufWritePost", "ModeChanged", "LspAttach", "LspDetach" },
		},
	},
	sections = {
		lualine_a = { { "mode", separator = { left = "" }, right_padding = 2 } },
		lualine_b = { "branch", "diff" },
		lualine_c = {
			{
				function()
					local names = vim.tbl_map(function(c) return c.name end, vim.lsp.get_clients({ bufnr = 0 }))
					return #names > 0 and ("[%s]"):format(table.concat(names, " & ")) or ""
				end,
				icon = "",
			},
			{ vim.ui.progress_status },
			"diagnostics",
		},
		lualine_x = { "filename" },
		lualine_y = { "filetype", "progress" },
		lualine_z = {
			{
				function() return os.date(" %H:%M") end,
				separator = { right = "" },
				left_padding = 2,
			},
		},
	},
	inactive_sections = { lualine_c = { "filename" }, lualine_x = { "location" } },
})
vim.api.nvim_create_autocmd("Progress", {
	group = vim.api.nvim_create_augroup("user.lualine", { clear = true }),
	callback = function()
		require("lualine").refresh({ place = { "statusline" } })
	end,
})

require("bufferline").setup({
	options = {
		numbers = "none",
		always_show_bufferline = true,
		auto_toggle_bufferline = true,
		diagnostics = "nvim_lsp",
		diagnostics_update_in_insert = false,
		diagnostics_update_on_event = true,
		indicator = { style = "none" },
		separator_style = { "", "" },
		themeable = true,
	},
	highlights = {
		background = { fg = "#787c99", bg = "none", bold = true, italic = true },
		buffer_selected = { fg = "#ffffff", bg = "none", bold = true, italic = true },
	},
})
map("n", "<leader>br", "<Cmd>BufferLineCloseRight<CR>", "Delete Buffers to the Right")
map("n", "<leader>bl", "<Cmd>BufferLineCloseLeft<CR>", "Delete Buffers to the Left")

require("dropbar").setup({
	menu = { win_configs = { border = "rounded" } },
	bar = {
		hover = false,
		enable = function(buf, win)
			if
				not vim.api.nvim_buf_is_valid(buf)
				or not vim.api.nvim_win_is_valid(win)
				or vim.fn.win_gettype(win) ~= ""
				or vim.wo[win].winbar ~= ""
				or vim.bo[buf].ft == "help"
				or vim.bo[buf].ft == ""
			then
				return false
			end
			return vim.bo[buf].ft == "markdown"
				or vim.treesitter.highlighter.active[buf] ~= nil
				or #vim.lsp.get_clients({ bufnr = buf, method = "textDocument/documentSymbol" }) > 0
		end,
		sources = function(buf)
			local sources = require("dropbar.sources")
			if vim.bo[buf].ft == "markdown" then
				return { sources.markdown }
			end
			if vim.bo[buf].buftype == "terminal" then
				return { sources.terminal }
			end
			return { require("dropbar.utils").source.fallback({ sources.lsp, sources.treesitter }) }
		end,
	},
})

--------------------------------------------------------------------------------
-- Coding
--------------------------------------------------------------------------------

local ts = require("nvim-treesitter")
ts.setup({ install_dir = vim.fn.stdpath("data") .. "/site" })

local function use_ts_proxy()
	local parsers = require("nvim-treesitter.parsers")
	for _, lang in ipairs(treesitter.languages) do
		local info = parsers[lang] and parsers[lang].install_info
		if info and info.url and info.url:match("^https://github%.com/") then
			info.url = proxy_url(info.url)
		end
	end
end

vim.api.nvim_create_autocmd("User", {
	group = vim.api.nvim_create_augroup("user.treesitter.proxy", { clear = true }),
	pattern = "TSUpdate",
	callback = use_ts_proxy,
})
use_ts_proxy()

if vim.fn.executable("tree-sitter") == 1 then
	local ok, installed = pcall(ts.get_installed)
	local installed_set = {}
	if ok and type(installed) == "table" then
		for _, lang in ipairs(installed) do
			installed_set[lang] = true
		end
	end
	local missing = vim.tbl_filter(function(lang) return not installed_set[lang] end, treesitter.languages)
	if #missing > 0 then
		ts.install(missing, { summary = true }):await(function(err)
			if err then
				return vim.notify("nvim-treesitter: parser install failed\n" .. tostring(err), vim.log.levels.ERROR)
			end
			vim.schedule(function()
				treesitter.clear_cache()
				for _, buf in ipairs(vim.api.nvim_list_bufs()) do
					if vim.api.nvim_buf_is_loaded(buf) then
						treesitter.attach(buf)
					end
				end
			end)
		end)
	end
end

require("luasnip").config.set_config({
	history = true,
	updateevents = "TextChanged,TextChangedI",
	enable_autosnippets = true,
})
require("luasnip.loaders.from_lua").lazy_load({
	paths = { vim.fn.stdpath("config") .. "/snippets" },
})
map({ "i", "s" }, "<C-h>", "<Plug>luasnip-next-choice", "Next snippet choice")

require("blink.cmp").setup({
	keymap = {
		preset = "none",
		["<CR>"] = { "accept", "fallback" },
		["<C-u>"] = { "cancel", "fallback" },
		["<C-n>"] = { "select_next", "fallback" },
		["<C-p>"] = { "select_prev", "fallback" },
		["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
		["<C-b>"] = { "scroll_documentation_up", "fallback" },
		["<C-f>"] = { "scroll_documentation_down", "fallback" },
		["<Tab>"] = { "snippet_forward", "fallback" },
		["<S-Tab>"] = { "snippet_backward", "fallback" },
	},
	appearance = { nerd_font_variant = "mono" },
	snippets = { preset = "luasnip" },
	completion = {
		menu = {
			border = "rounded",
			max_height = 8,
			winhighlight = "Normal:None,CursorLine:BlinkCmpMenuSelection,Search:None",
			scrollbar = false,
			draw = {
				treesitter = { "lsp" },
				columns = { { "label", "label_description", gap = 1 }, { "kind_icon" } },
			},
		},
		list = { selection = { preselect = true, auto_insert = false } },
		documentation = { auto_show = true, window = { border = "rounded", scrollbar = false } },
		accept = { auto_brackets = { enabled = false } },
		trigger = {
			prefetch_on_insert = false,
			show_on_x_blocked_trigger_characters = { "'", '"', "(", "{" },
		},
	},
	signature = { enabled = true, window = { border = "rounded" } },
	sources = {
		default = { "lsp", "path", "snippets", "buffer" },
		providers = {
			lsp = {
				fallbacks = { "buffer" },
				transform_items = function(_, items)
					local snippet = require("blink.cmp.types").CompletionItemKind.Snippet
					for _, item in ipairs(items) do
						if item.kind == snippet then
							item.score_offset = item.score_offset - 3
						end
					end
					return items
				end,
			},
		},
	},
	fuzzy = { implementation = "prefer_rust_with_warning" },
})

local conform = require("conform")
conform.setup({
	format_on_save = function(bufnr)
		if not (vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat) then
			return { timeout_ms = 1000, lsp_format = "fallback" }
		end
	end,
	formatters_by_ft = {
		c = { "clang_format" },
		cls = { "tex-fmt" },
		cpp = { "clang_format" },
		css = { "dprint" },
		html = { "prettier" },
		javascript = { "prettier" },
		json = { "jq" },
		jsonc = { "prettier" },
		lua = { "stylua" },
		markdown = { "prettier" },
		nix = { "alejandra" },
		python = { "ruff_format" },
		rust = { "rustfmt" },
		tex = { "tex-fmt" },
		typescript = { "prettier" },
		yaml = { "yamlfmt" },
	},
	formatters = {
		["tex-fmt"] = { prepend_args = { "--nowrap" } },
	},
})
map({ "n", "x" }, "<leader>F", function()
	conform.format({ async = true, lsp_format = "fallback" })
end, "Format Document")

vim.g.vimtex_view_method = "general"
vim.g.vimtex_view_general_viewer = "echo"
vim.g.vimtex_compiler_method = "latexmk"
vim.g.vimtex_fold_enabled = 1
vim.g.vimtex_compiler_latexmk = {
	aux_dir = vim.fn.isdirectory("/dev/shm") == 1 and "/dev/shm/" or nil,
	out_dir = "./",
	callback = 1,
	continuous = 1,
	options = { "-synctex=0" },
}

--------------------------------------------------------------------------------
-- Editor
--------------------------------------------------------------------------------

local flash = require("flash")
flash.setup({
	labels = "asdfghjklqwertyuiopzxcvbnm",
	remote = { remote_op = { restore = true, motion = true } },
	label = { uppercase = false },
	modes = {
		char = { enabled = false },
		treesitter = { highlight = { backdrop = true } },
	},
})
map({ "n", "x", "o" }, ",", function() flash.jump() end, "Flash")

local oil = require("oil")
oil.setup({
	watch_for_changes = true,
	view_options = { show_hidden = true },
	cleanup_delay_ms = false,
	float = { max_width = 0.6 },
	preview = { border = "rounded" },
	progress = { border = "rounded" },
	keymaps = {
		["<C-s>"] = false,
		["<C-h>"] = false,
		["<C-l>"] = false,
		["<C-p>"] = "actions.preview",
		["<CR>"] = "actions.select",
		["<BS>"] = "actions.parent",
		["-"] = "actions.close",
	},
})
map("n", "-", function() oil.open_float() end, "Open parent directory")

require("outline").setup({
	preview_window = { live = true, border = "rounded" },
})
map("n", "<leader>o", "<Cmd>Outline<CR>", "Outline")

require("toggleterm").setup({
	size = function(term)
		if term.direction == "horizontal" then
			return 15
		elseif term.direction == "vertical" then
			return math.floor(vim.o.columns * 0.4)
		end
	end,
	direction = "float",
	float_opts = { border = "rounded", winblend = 20, title_pos = "center" },
})
map({ "n", "t" }, [[<C-\>]], "<Cmd>ToggleTerm<CR>", "Toggle Terminal")

require("nvim-autopairs").setup()
