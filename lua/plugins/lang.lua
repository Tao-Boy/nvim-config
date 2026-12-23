local github = require("utils.github")

return {
	{
		github.source("lervag/vimtex"),
		ft = { "tex", "bib" },
		init = function()
			-- vimtex reads these globals from its ftplugin, so they must be set first.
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
