local github = require("utils.github")
local treesitter = require("config.treesitter")

return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		event = { "BufReadPre", "BufNewFile" },
		cmd = { "TSInstall", "TSUpdate", "TSUninstall", "TSLog" },
		build = ":TSUpdate",
		config = function()
			local ts = require("nvim-treesitter")
			ts.setup({ install_dir = vim.fn.stdpath("data") .. "/site" })

			local function use_proxy()
				local parsers = require("nvim-treesitter.parsers")
				for _, lang in ipairs(treesitter.languages) do
					local info = parsers[lang] and parsers[lang].install_info
					if info and info.url and info.url:match("^https://github%.com/") then
						info.url = github.proxy_url(info.url)
					end
				end
			end

			vim.api.nvim_create_autocmd("User", {
				group = vim.api.nvim_create_augroup("user.treesitter.proxy", { clear = true }),
				pattern = "TSUpdate",
				callback = use_proxy,
			})
			use_proxy()

			if vim.fn.executable("tree-sitter") ~= 1 then
				return
			end
			local ok, installed = pcall(ts.get_installed)
			local installed_set = {}
			if ok and type(installed) == "table" then
				for _, lang in ipairs(installed) do
					installed_set[lang] = true
				end
			end
			local missing = vim.tbl_filter(function(lang)
				return not installed_set[lang]
			end, treesitter.languages)
			if #missing == 0 then
				return
			end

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
		end,
	},
	{
		"L3MON4D3/LuaSnip",
		submodules = false,
		event = { "InsertEnter", "CmdlineEnter" },
		keys = {
			{ "<C-h>", "<Plug>luasnip-next-choice", mode = { "i", "s" }, desc = "Next snippet choice" },
		},
		config = function()
			require("luasnip").config.set_config({
				history = true,
				updateevents = "TextChanged,TextChangedI",
				enable_autosnippets = true,
			})
			require("luasnip.loaders.from_lua").lazy_load({
				paths = { vim.fn.stdpath("config") .. "/snippets" },
			})
		end,
	},
	{
		"saghen/blink.cmp",
		dependencies = { "L3MON4D3/LuaSnip" },
		version = "1.*",
		event = { "InsertEnter", "CmdlineEnter" },
		opts = {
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
		},
	},
	{
		"stevearc/conform.nvim",
		event = { "BufReadPre", "BufNewFile" },
		cmd = { "ConformInfo" },
		keys = {
			{
				"<leader>F",
				function()
					require("conform").format({ async = true, lsp_format = "fallback" })
				end,
				mode = { "n", "x" },
				desc = "Format Document",
			},
		},
		opts = {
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
		},
	},
	{
		"lervag/vimtex",
		ft = { "tex", "bib" },
		init = function()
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
		end,
	},
}
