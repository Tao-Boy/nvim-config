return {
	-- Math fonts
	{ "tit", [[\textit{$0}]], scope = "any" },
	{ "ttt", [[\texttt{$0}]], scope = "any" },
	{ "tbf", [[\textbf{$0}]], scope = "any" },
	{ "eph", [[\emph{$0}]], scope = "any" },

	-- Math commands
	{ "bb1", [[\mathbbm{1}]], priority = 2000 },
	{ "cv", [[\conv]] },
	{ "vb", { [[\vb{$1}]], [[\vb*{$1}]] } },
	{ "vu", { [[\vu{$1}]], [[\vu*{$1}]] } },
	{ "tr", [[\tr]] },
	{ "aut", [[\Aut]] },
	{ "gal", [[\Gal]] },
	{ "rank", [[\rank]] },
	{ "vol", [[\Vol]] },
	{ "--", [[\longleftrightarrow]] },
	{ "dd", [[\d ]] },
	{ "bmod", [[\bmod{$1}]], inside = true, priority = 2000 },
	{ "nmod", [[\nmod{$1}]], inside = true, priority = 2000 },
	{ "pmod", [[\pmod{$1}]], inside = true, priority = 2000 },
	{ "SI", [[\SI{$1}{$2}]], inside = true, priority = 2000 },
	{ "cond", [[\cond($1)]], inside = true, priority = 2000 },
	{ "cqty", [[\complexqty{$1}{$2}]], inside = true, priority = 2000 },
	{ "pr", [[\Pr]], inside = true },
	{ "sch", [[\Sch]] },
	{ "bv", [[\bigg\vert]], priority = 2000 },
	{ "\\psii", [[\psi_i]], priority = 3000 },
	{ "\\varphii", [[\varphi_i]], priority = 3000 },
	{ "\\psi~", [[\tilde{\psi}]], priority = 3000 },
	{ "\\varphi~;", [[\tilde{\varphi}]], priority = 3000 },
	{ "ed", [[\ed]] },

	-- Environments
	{ "mk", [[\($1\)]], scope = "text" },
	{ "dm", "\\[\n  $1\n\\]", scope = "text" },
	{ "beg", "\\begin{$1}[$2]\n  $0\n\\end{$1}", scope = "line" },
	{ "ben", "\\begin{enumerate}[${1:(a)}]\n  \\item $0\n\\end{enumerate}", scope = "line" },
	{ "bit", "\\begin{itemize}\n  \\item $0\n\\end{itemize}", scope = "line" },
	{ "im", [[\item]], scope = "item_line" },
	{ "case", "\\begin{cases}\n  $0\n\\end{cases}" },
	{ "bal", "\\begin{align*}\n  $0\n\\end{align*}", scope = "text" },
	{ "bcr", "\\begin{center}\n  $0\n\\end{center}", scope = "line" },
	{ "cha", [[\chapter{$1}]], scope = "text_line" },
	{ "par", [[\paragraph{$1}]], scope = "text_line" },
	{ "sec", { [[\section{$1}]], [[\section*{$1}]] }, scope = "text_line" },
	{ "ssec", { [[\subsection{$1}]], [[\subsection*{$1}]] }, scope = "text_line" },

	-- Matrices
	{ "II3", "\\begin{bmatrix}\n  1 & & \\\\\n  & 1 & \\\\\n  & & 1 \\\\\n\\end{bmatrix}", priority = 2000 },
	{ "II4", "\\begin{bmatrix}\n  1 & & & \\\\\n  & 1 & & \\\\\n  & & 1 & \\\\\n  & & & 1 \\\\\n\\end{bmatrix}", priority = 2000 },
	{ "II5", "\\begin{bmatrix}\n  1 & & & &\\\\\n  & 1 & & &\\\\\n  & & 1 & &\\\\\n  & & & 1 &\\\\\n  & & & & 1\\\\\n\\end{bmatrix}", priority = 2000 },
	{ "II6", "\\begin{bmatrix}\n  1 & & & & &\\\\\n  & 1 & & & &\\\\\n  & & 1 & & &\\\\\n  & & & 1 & &\\\\\n  & & & & 1 &\\\\\n  & & & & & 1\\\\\n\\end{bmatrix}", priority = 2000 },

	-- Derivatives
	{ "pv", { [[\pdv{$1}{$2}]], [[\pdv[$1]{$2}{$3}]] } },

	-- Physics braket
	{ "bra", [[\bra{$1}]], inside = true },
	{ "ket", [[\ket{$1}]], inside = true },
	{ "bk", { [[\braket{$1}{$2}]], [[\braket{$1}{$2}{$3}]] } },
	{ "kb", [[\dyad{$1}{$2}]] },
	{ "lrs", [[{\left( $1 \right)}]], inside = true },
	{ "lrb", [[{\left\{ $1 \right\}}]], inside = true },
	{ "lrm", [[{\left[ $1 \right]}]], inside = true },

	-- Completion
	{ "argument_fraction", [[\frac{%1}{$1}]], priority = 3000, pattern = true },
	{ "int", [[\int_{$1}^{$2} $3 \d $4]], inside = true },
	{ "oint", [[\oint_{$1}^{$2} $3 \d $4]], inside = true, priority = 2000 },
	{ "2int", [[\int_{$1}^{$2}\int_{$3}^{$4} $5 \d $6\d $7]], inside = true, priority = 2000 },
	{ "iint", [[\iint_{${1:-\infty}}^{${2:\infty}} $3 \d $4]], inside = true, priority = 2000 },
	{ "lint", [[\int_{${1:\infty}} $2 \d $3]], inside = true, priority = 2000 },
}
