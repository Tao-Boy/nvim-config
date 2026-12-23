local github = require("utils.github")

return {
	{
		github.source("L3MON4D3/LuaSnip"),
		event = { "InsertEnter", "CmdlineEnter" },
		config = function()
			local luasnip = require("luasnip")
			luasnip.config.set_config({
				history = true,
				updateevents = "TextChanged,TextChangedI",
				enable_autosnippets = true,
			})
			require("luasnip.loaders.from_lua").lazy_load({
				paths = { vim.fn.stdpath("config") .. "/snippets" },
			})
			vim.keymap.set({ "i", "s" }, "<C-h>", "<Plug>luasnip-next-choice", { desc = "Next snippet choice" })
		end,
	},
	{
		github.source("saghen/blink.cmp"),
		main = "blink.cmp",
		dependencies = { github.source("L3MON4D3/LuaSnip") },
		version = vim.version.range("1"),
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
			-- blink.cmp downloads its prebuilt fuzzy matcher for the checked out tag on its own.
			fuzzy = { implementation = "prefer_rust_with_warning" },
		},
	},
	{
		github.source("stevearc/conform.nvim"),
		main = "conform",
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
				if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
					return
				end
				return { timeout_ms = 1000, lsp_format = "fallback" }
			end,
			formatters_by_ft = {
				yaml = { "yamlfmt" },
				nix = { "alejandra" },
				lua = { "stylua" },
				rust = { "rustfmt" },
				python = { "ruff_format" },
				c = { "clang_format" },
				cpp = { "clang_format" },
				css = { "dprint" },
				markdown = { "prettier" },
				javascript = { "prettier" },
				typescript = { "prettier" },
				html = { "prettier" },
				json = { "jq" },
				jsonc = { "prettier" },
				tex = { "tex-fmt" },
				cls = { "tex-fmt" },
			},
			formatters = {
				["tex-fmt"] = { prepend_args = { "--nowrap" } },
			},
		},
	},
}
