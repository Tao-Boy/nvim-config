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

			-- Keep parser downloads on the same GitHub proxy as plugin downloads.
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

			-- Only install parsers that are genuinely missing and when tree-sitter CLI is available.
			if vim.fn.executable("tree-sitter") ~= 1 then
				return
			end
			local ok_installed, installed = pcall(ts.get_installed)
			local installed_set = {}
			if ok_installed and type(installed) == "table" then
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

			local task = ts.install(missing, { summary = true })
			task:await(function(err)
				if err then
					return vim.notify(
						"nvim-treesitter: parser installation failed\n" .. tostring(err),
						vim.log.levels.ERROR
					)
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
}
