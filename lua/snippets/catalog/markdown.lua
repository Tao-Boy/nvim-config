return {
	-- Math fonts
	{ "tit", "*$0*", scope = "any" },
	{ "tbf", "**$0**", scope = "any" },
	{ "ttt", "`$0`", scope = "any" },

	-- Md environments
	{ "mk", "$$1$", scope = "text" },
	{ "dm", "$$\n$1\n$$", scope = "text" },
	{ "h1", "# $1", scope = "line" },
	{ "h2", "## $1", scope = "line" },
	{ "h3", "### $1", scope = "line" },
	{ "h4", "#### $1", scope = "line" },
	{ "h5", "##### $1", scope = "line" },
	{ "h6", "###### $1", scope = "line" },
	{ "bit", "- $0", scope = "line" },
	{ "ben", "1. $0", scope = "line" },
	{ "im", "- ", scope = "line" },
	{ "bcd", "```${1:lang}\n$0\n```", scope = "line" },
	{ "bqt", "> $0", scope = "line" },
	{ "lnk", "[${1:text}](${2:url})", scope = "any" },
	{ "img", "![${1:alt}](${2:url})", scope = "any" },

	-- Paired delimiters
	{ "lrs", [[\left( $1 \right)]], inside = true },
	{ "lrb", [[\left\{ $1 \right\}]], inside = true },
	{ "lrm", "\\left[ $1 \\right]", inside = true },

	-- Completion
	{ "int", [[\int_{$1}^{$2} $3 \,d $4]], inside = true },
	{ "oint", [[\oint_{$1}^{$2} $3 \,d $4]], inside = true, priority = 2000 },
	{ "iint", [[\iint_{${1:-\infty}}^{${2:\infty}} $3 \,d $4]], inside = true, priority = 2000 },
	{ "lint", [[\int_{${1:\infty}} $2 \,d $3]], inside = true, priority = 2000 },
	{ "2int", [[\int_{$1}^{$2}\int_{$3}^{$4} $5 \,d $6\,d $7]], inside = true, priority = 2000 },
}
