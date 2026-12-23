return {
	cmd = { "texlab" },
	filetypes = { "tex", "bib" },
	root_markers = { ".latexmkrc", "latexmkrc", ".texlabroot", "texlabroot", "Tectonic.toml", ".git" },
	settings = {
		texlab = {
			chktex = {
				onOpenAndSave = true,
				onEdit = false,
			},
		},
	},
}
