local github = require("utils.github")
local treesitter = require("config.treesitter")

return {
	{
		github.source("nvim-treesitter/nvim-treesitter"),
		lazy = false,
		build = ":TSUpdate",
		config = function()
			local ts = require("nvim-treesitter")
			ts.setup({ install_dir = vim.fn.stdpath("data") .. "/site" })

			-- Keep parser downloads on the same GitHub proxy as plugin downloads.
			local function use_proxy()
				local parsers = require("nvim-treesitter.parsers")
				for _, lang in ipairs(treesitter.languages) do
					local info = parsers[lang] and parsers[lang].install_info
					if info and info.url and info.url:match("^https://github.com/") then
						info.url = "https://gh-proxy.org/" .. info.url
					end
				end
			end

			vim.api.nvim_create_autocmd("User", { pattern = "TSUpdate", callback = use_proxy })
			use_proxy()
			local task = ts.install(treesitter.languages, { summary = true })
			task:await(function(err)
				if err then
					return vim.notify("nvim-treesitter: parser installation failed\n" .. tostring(err), vim.log.levels.ERROR)
				end
				vim.schedule(function()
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
