return {
	cmd = { "harper-ls", "--stdio" },
	filetypes = { "markdown", "tex", "plaintex", "text", "gitcommit" },
	root_markers = { ".git" },
	settings = {
		["harper-ls"] = {
			dialect = "American",
		},
	},
}
