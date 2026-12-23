return {
	cmd = { "texlab" },
	filetypes = { "tex", "bib" },
	root_markers = { ".latexmkrc", "latexmkrc", ".texlabroot", "texlabroot", "Tectonic.toml", ".git" },
	settings = {
		texlab = {
			build = {
				executable = "tectonic",
				args = { "-X", "compile", "%f", "--synctex", "--keep-logs", "--keep-intermediates" },
				onSave = true,
			},
			chktex = {
				onOpenAndSave = true,
				onEdit = false,
			},
		},
	},
}
