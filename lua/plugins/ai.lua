local github = require("utils.github")

local function build_avante(plugin)
	local cmd = vim.fn.has("win32") == 1
			and { "powershell", "-ExecutionPolicy", "Bypass", "-File", "Build.ps1", "-BuildFromSource", "false" }
		or { "bash", "build.sh" }
	vim.notify("avante.nvim: downloading prebuilt libraries ...")
	vim.system(cmd, { cwd = plugin.path, text = true }, function(res)
		vim.schedule(function()
			if res.code == 0 then
				vim.notify("avante.nvim: build finished")
			else
				vim.notify("avante.nvim: build failed\n" .. (res.stderr or ""), vim.log.levels.ERROR)
			end
		end)
	end)
end

local function api(name, ...)
	local args = { ... }
	return function()
		require("avante.api")[name](unpack(args))
	end
end

return {
	{
		github.source("yetone/avante.nvim"),
		dependencies = {
			github.source("ColinKennedy/mega.logging"),
			github.source("ColinKennedy/mega.cmdparse"),
			github.source("MunifTanjim/nui.nvim"),
			github.source("nvim-lua/plenary.nvim"),
			github.source("folke/snacks.nvim"),
		},
		cmd = {
			"Avante",
			"AvanteAsk",
			"AvanteBuild",
			"AvanteChat",
			"AvanteChatNew",
			"AvanteClear",
			"AvanteEdit",
			"AvanteHistory",
			"AvanteModels",
			"AvanteSwitchProvider",
			"AvanteToggle",
		},
		keys = {
			{ "<leader>aa", api("ask"), mode = { "n", "v" }, desc = "avante: ask" },
			{ "<leader>an", api("ask", { new_chat = true }), mode = { "n", "v" }, desc = "avante: create new ask" },
			{ "<leader>ae", api("edit"), mode = "v", desc = "avante: edit" },
			{ "<leader>ah", api("select_history"), desc = "avante: select history" },
			{ "<leader>a?", api("select_model"), desc = "avante: select model" },
			{ "<leader>at", function() require("avante").toggle() end, desc = "avante: toggle" },
			{ "<leader>as", function() require("avante").toggle.suggestion() end, desc = "avante: toggle suggestion" },
		},
		build = build_avante,
		opts = {
			provider = "claude",
			providers = {
				claude = {
					model = "claude-opus-5-5",
					context_window = 1000000,
					extra_request_body = { max_tokens = 64000, output_config = { effort = "high" } },
				},
			},
			input = { provider = "snacks" },
			selector = { provider = "snacks" },
			windows = {
				width = 35,
				sidebar_header = { rounded = true },
				edit = { border = "rounded" },
				ask = { border = "rounded" },
			},
			mappings = { suggestion = { accept = "<C-y>" } },
		},
		config = function(_, opts)
			require("avante").setup(opts)
			-- avante keeps one suggestion engine per tab page. Reuse the first one
			-- so accepting suggestions also works in later tabs.
			setmetatable(require("avante").suggestions, {
				__index = function(engines)
					local _, engine = next(engines)
					return engine
				end,
			})
		end,
	},
}
