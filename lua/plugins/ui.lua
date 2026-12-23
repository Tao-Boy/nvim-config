local github = require("utils.github")
local icons = require("utils.custom").icons

local startup ---@type {ms: number, loaded: integer, total: integer}?
local function startup_section()
	if not startup then
		local now = vim.uv.clock_gettime("realtime")
		local plugins = require("zpack.api").get_plugins()
		local loaded = 0
		for _, plugin in ipairs(plugins) do
			if plugin.status == "loaded" then
				loaded = loaded + 1
			end
		end
		startup = {
			ms = (now.sec * 1e9 + now.nsec - vim.v.starttime) / 1e6,
			loaded = loaded,
			total = #plugins,
		}
	end
	return {
		align = "center",
		text = {
			{ "⚡ Neovim loaded ", hl = "footer" },
			{ ("%d/%d"):format(startup.loaded, startup.total), hl = "special" },
			{ " plugins in ", hl = "footer" },
			{ ("%.2fms"):format(startup.ms), hl = "special" },
		},
	}
end

local function lsp_clients()
	local names = vim.tbl_map(function(client)
		return client.name
	end, vim.lsp.get_clients({ bufnr = 0 }))
	return #names > 0 and ("[%s]"):format(table.concat(names, " & ")) or ""
end

return {
	{
		github.source("folke/snacks.nvim"),
		lazy = false,
		priority = 1000,
		opts = {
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
⡝⡵⡕⡀⠑⠳⠿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠿⠛⢉⡠⡲⡫⡪⡪⡣
					]],
				},
				sections = {
					{ section = "header" },
					{ section = "keys", padding = 1 },
					{ section = "recent_files", title = "Recent Files", limit = 5, padding = 1, indent = 2 },
					startup_section,
				},
			},
		},
		config = function(_, opts)
			local Snacks = require("snacks")
			Snacks.setup(opts)

			local function pick(name, picker_opts)
				return function()
					Snacks.picker[name](picker_opts)
				end
			end

			vim.keymap.set("n", "<leader>ff", pick("files"), { desc = "Find Files" })
			vim.keymap.set("n", "<leader>fg", pick("grep"), { desc = "Grep" })
			vim.keymap.set("n", "<leader>fb", pick("buffers"), { desc = "Buffers" })
			vim.keymap.set("n", "<leader>fr", pick("recent"), { desc = "Recent" })
			vim.keymap.set("n", "<leader>fd", pick("diagnostics"), { desc = "Diagnostics" })
			vim.keymap.set("n", "<leader>fc", pick("files", { cwd = vim.fn.stdpath("config") }), { desc = "Find Config File" })
			vim.keymap.set({ "n", "x" }, "<leader>fw", pick("grep_word", { live = true }), { desc = "Visual selection or word" })

			-- Toggles
			Snacks.toggle.diagnostics():map("<leader>td")
			Snacks.toggle.inlay_hints():map("<leader>th")
			Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>tw")
			Snacks.toggle.option("relativenumber", { name = "Relative Number" }):map("<leader>tr")
			Snacks.toggle({
				name = "Autoformat (Global)",
				get = function()
					return not vim.g.disable_autoformat
				end,
				set = function(state)
					vim.g.disable_autoformat = not state
				end,
			}):map("<leader>tf")
		end,
	},
	{
		github.source("folke/persistence.nvim"),
		main = "persistence",
		event = { "BufReadPost", "BufNewFile" },
		keys = {
			{ "<leader>qs", function() require("persistence").load() end, desc = "Restore Session" },
			{ "<leader>qS", function() require("persistence").select() end, desc = "Select Session" },
			{ "<leader>ql", function() require("persistence").load({ last = true }) end, desc = "Restore Last Session" },
			{ "<leader>qd", function() require("persistence").stop() end, desc = "Don't Save Current Session" },
		},
		opts = {},
	},
	{
		github.source("folke/noice.nvim"),
		main = "noice",
		dependencies = { github.source("MunifTanjim/nui.nvim") },
		event = "VeryLazy",
		opts = {
			lsp = {
				-- Native LspProgress -> vim.ui.progress_status in lualine handles LSP progress
				progress = { enabled = false },
				override = { ["vim.lsp.util.convert_input_to_markdown_lines"] = true },
			},
			presets = { bottom_search = true, command_palette = true, long_message_to_split = true },
			routes = {
				{ filter = { event = "msg_show", find = "vim.pack" } },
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
		},
	},
	{
		github.source("folke/which-key.nvim"),
		event = { "BufReadPost", "BufNewFile" },
		keys = {
			{
				"<leader>?",
				function()
					require("which-key").show({ global = false })
				end,
				desc = "Buffer Local Keymaps (which-key)",
			},
		},
		config = function()
			local wk = require("which-key")
			wk.setup({
				show_help = false,
				preset = "helix",
				icons = { mappings = vim.g.have_nerd_font },
				win = { border = "rounded", title_pos = "center" },
			})
			wk.add({
				{ "<leader>b", group = "Buffer Operations" },
				{ "<leader>c", group = "Code Operations" },
				{ "<leader>f", group = "Find Operations" },
				{ "<leader>l", group = "Latex" },
				{ "<leader>q", group = "Session" },
				{ "<leader>t", group = "Toggle" },
			})
		end,
	},
	{
		github.source("nvim-lualine/lualine.nvim"),
		dependencies = { github.source("nvim-tree/nvim-web-devicons") },
		event = { "BufReadPost", "BufNewFile" },
		config = function()
			local auto = require("lualine.themes.auto")
			for _, mode in ipairs({ "insert", "normal", "visual", "command", "replace", "inactive", "terminal" }) do
				if auto[mode] and auto[mode].c then
					auto[mode].c.bg = "NONE"
				end
			end
			require("lualine").setup({
				options = {
					theme = auto,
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
					lualine_c = { { lsp_clients, icon = "" }, { vim.ui.progress_status }, "diagnostics" },
					lualine_x = { "filename" },
					lualine_y = { "filetype", "progress" },
					lualine_z = {
						{
							function()
								return os.date(" %H:%M")
							end,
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
		end,
	},
	{
		github.source("akinsho/bufferline.nvim"),
		dependencies = { github.source("nvim-tree/nvim-web-devicons") },
		event = { "BufReadPost", "BufNewFile" },
		config = function()
			vim.o.tabline = " "
			vim.o.showtabline = 2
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
			vim.keymap.set("n", "<leader>br", "<Cmd>BufferLineCloseRight<CR>", { desc = "Delete Buffers to the Right" })
			vim.keymap.set("n", "<leader>bl", "<Cmd>BufferLineCloseLeft<CR>", { desc = "Delete Buffers to the Left" })
		end,
	},
	{
		github.source("Bekaboo/dropbar.nvim"),
		event = { "BufReadPost", "BufNewFile" },
		config = function()
			require("dropbar").setup({
				icons = { kinds = { symbols = icons.kind_with_space } },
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
		end,
	},
}
