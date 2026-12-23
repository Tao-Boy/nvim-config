local ls = require("luasnip")
local s, sn, t, i, f, c = ls.snippet, ls.snippet_node, ls.text_node, ls.insert_node, ls.function_node, ls.choice_node
local fmta = require("luasnip.extras.fmt").fmta
local rep = require("luasnip.extras").rep
local line_begin = require("luasnip.extras.expand_conditions").line_begin

-- VimTeX context predicates (inlined so no external utils module is needed)
local function in_env(env)
	if vim.fn.exists("*vimtex#env#is_inside") == 0 then
		return false
	end
	local pos = vim.fn["vimtex#env#is_inside"](env)
	return pos[1] ~= 0 or pos[2] ~= 0
end

local function in_math()
	return vim.fn.exists("*vimtex#syntax#in_mathzone") == 1 and vim.fn["vimtex#syntax#in_mathzone"]() == 1
end

local function in_text()
	return not in_math()
end

local function in_item()
	return in_env("itemize") or in_env("enumerate")
end

-- Compact builders for the 268 autosnippets
local out = {}
local function add(trig, nodes, cond, opts)
	local ctx = vim.tbl_extend("force", { trig = trig, snippetType = "autosnippet" }, opts or {})
	out[#out + 1] = s(ctx, nodes, cond and { condition = cond } or {})
end

local function m_txt(list, opts)
	for _, e in ipairs(list) do
		local o = vim.tbl_extend("force", {}, opts or {}, e[3] or {})
		add(e[1], { t(e[2]) }, in_math, o)
	end
end

local function m_fmt(list, opts)
	for _, e in ipairs(list) do
		local o = vim.tbl_extend("force", {}, opts or {}, e[4] or {})
		add(e[1], fmta(e[2], e[3] or {}), in_math, o)
	end
end

local function cap(idx, upper)
	return f(function(_, snip)
		local v = snip.captures[idx]
		return upper and string.upper(v) or v
	end)
end

---------------------------------------------------------------------------
-- 1. Math symbols
---------------------------------------------------------------------------
m_txt({
	-- Dots
	{ "...", "\\dots" },
	{ "c.", "\\cdot" },
	{ "o.", "\\odot" },
	{ "\\cdot.", "\\cdots" },
	{ "v.", "\\vdot" },
	{ "\\vdot.", "\\vdots" },
	-- Equality & inequality
	{ "!=", "\\neq" },
	{ "==", "&=" },
	{ "~=", "\\approx" },
	{ "~~", "\\sim" },
	{ ">=", "\\geq" },
	{ "<=", "\\leq" },
	{ "\\leq=", "&\\leq" },
	{ "\\geq=", "&\\geq" },
	{ ">>", "\\gg" },
	{ "<<", "\\ll" },
	{ "eqv", "\\equiv" },
	-- Logic
	{ "iff", "\\iff" },
	{ "=>", "\\implies" },
	{ "inn", "\\in" },
	{ "notin", "not\\in" },
	{ "aa", "\\forall", { wordTrig = true } },
	{ "ee", "\\exists", { wordTrig = true } },
	{ "land", "\\land", { wordTrig = true } },
	{ "lor", "\\lor", { wordTrig = true } },
	-- Arrows
	{ "to", "\\to" },
	{ "mto", "\\mapsto", { priority = 1001 } },
	{ "get", "\\gets" },
	{ "up", "\\uparrow" },
	{ "down", "\\downarrow" },
	-- Sets
	{ "\\\\\\", "\\setminus" },
	{ "mid", "\\mid" },
	{ "cap", "\\cap" },
	{ "cup", "\\cup" },
	{ "sub", "\\subset" },
	{ "emp", "\\emptyset", { wordTrig = true, priority = 2000 } },
	-- Binary ops
	{ "+-", "\\pm" },
	{ "-+", "\\mp" },
	{ "xx", "\\times" },
	{ "cir", "\\circ" },
	{ "ot", "\\otimes" },
	{ "op", "\\oplus" },
	{ "<>", "\\diamond" },
	-- Super/subscripts
	{ "sr", "^2" },
	{ "cb", "^3" },
	{ "inv", "^{-1}" },
	{ "**", "^*" },
	{ "tp", "^\\top" },
	{ "dr", "^\\dagger" },
	{ "cc", "^c", { wordTrig = true } },
	{ "++", "^+", { wordTrig = true } },
	{ "--", "^-", { wordTrig = true, priority = 2000 } },
	-- Misc symbols & integrals
	{ "oo", "\\infty" },
	{ "perp", "\\perp" },
	{ "hbar", "\\hbar", { priority = 1500 } },
	{ "ell", "\\ell", { wordTrig = true, priority = 2000 } },
	{ "ns", "\\unlhd" },
	{ "not", "\\not", { priority = 2000 } },
	{ "par", "\\partial", { priority = 2000 } },
	{ "nabla", "\\nabla", { wordTrig = true } },
	{ "neg", "\\neg", { wordTrig = true } },
	{ "po", "\\propto", { wordTrig = true } },
	{ "##", "\\#" },
	{ "ii", "\\int", { wordTrig = true } },
	{ "oii", "\\oint", { wordTrig = true, priority = 2000 } },
	{ "lhs", "\\mathrm{L.H.S}" },
	{ "rhs", "\\mathrm{R.H.S}" },
}, { wordTrig = false })

m_fmt({
	{ "b|", "\\Big|_{<>}", { i(1) } },
	{ "jk", "_{<>}", { i(1) } },
	{ "kj", "^{<>}", { i(1) } },
}, { wordTrig = false })

---------------------------------------------------------------------------
-- 2. Greek letters
---------------------------------------------------------------------------
m_txt({
	{ ";A", "\\Alpha" }, { ";a", "\\alpha" },
	{ ";b", "\\beta" }, { ";B", "\\Beta" },
	{ ";g", "\\gamma" }, { ";G", "\\Gamma" },
	{ ";d", "\\delta" }, { ";D", "\\Delta" },
	{ "eps", "\\epsilon" }, { "vps", "\\varepsilon" }, { "Eps", "\\Epsilon" },
	{ ";z", "\\zeta" }, { ";Z", "\\Zeta" },
	{ "eta", "\\eta" }, { "Eta", "\\Eta" },
	{ ";t", "\\theta" }, { ";T", "\\Theta" },
	{ "iot", "\\iota" }, { "Iot", "\\Iota" },
	{ "kap", "\\kappa" }, { "Kap", "\\Kappa" },
	{ "lam", "\\lambda" }, { "Lam", "\\Lambda" },
	{ "mu", "\\mu" }, { "Mu", "\\Mu" },
	{ "nu", "\\nu" }, { "Nu", "\\Nu" },
	{ "pi", "\\pi" }, { "\\pii", "p_i", { priority = 2000 } }, { "Pi", "\\Pi" },
	{ "rho", "\\rho" }, { "Rho", "\\Rho" },
	{ "sig", "\\sigma" }, { "Sig", "\\Sigma" },
	{ "tau", "\\tau" }, { "Tau", "\\Tau" },
	{ "ups", "\\ups" }, { "Ups", "\\Ups" },
	{ "phi", "\\phi" }, { "Phi", "\\Phi" }, { "vhi", "\\varphi" }, { "Vhi", "\\Varphi" },
	{ "chi", "\\chi" }, { "Chi", "\\Chi" },
	{ "psi", "\\psi" }, { "Psi", "\\Psi" },
	{ "ome", "\\omega" }, { "Ome", "\\Omega" },
}, { wordTrig = false })

---------------------------------------------------------------------------
-- 3. Fonts
---------------------------------------------------------------------------
m_fmt({
	{ "msf", "\\mathsf{<>}", { i(0) } },
	{ "bm", "\\bm{<>}", { i(1) } },
	{ "bf", "\\mathbf{<>}", { i(1) } },
	{ "cal", "\\mathcal{<>}", { i(0) } },
	{ "scr", "\\mathscr{<>}", { i(0) } },
	{ "mbb", "\\mathbb{<>}", { i(0) } },
	{ "mrm", "\\mathrm{<>}", { i(0) } },
})
for _, e in ipairs({
	{ "tit", "\\textit{<>}" },
	{ "ttt", "\\texttt{<>}" },
	{ "tbf", "\\textbf{<>}" },
	{ "eph", "\\emph{<>}" },
}) do
	add(e[1], fmta(e[2], { i(0) }), nil)
end
m_txt({
	{ "PP", "\\mathcal{P}" },
	{ "SS", "\\mathcal{S}" },
	{ "LL", "\\mathcal{L}" },
	{ "FF", "\\mathscr{F}" },
	{ "IS", "\\mathcal{IS}" },
}, { priority = 3000 })

---------------------------------------------------------------------------
-- 4. Math commands, accents & operators
---------------------------------------------------------------------------
m_txt({
	-- Trig, logs & vector calculus
	{ "sin", "\\sin" }, { "asin", "\\arcsin" },
	{ "cos", "\\cos" }, { "acos", "\\arccos" },
	{ "tan", "\\tan" }, { "atan", "\\arctan" },
	{ "cot", "\\cot" }, { "acot", "\\arccot" },
	{ "csc", "\\csc" }, { "acsc", "\\arccsc" },
	{ "sec", "\\sec" }, { "asec", "\\arcsec" },
	{ "log", "\\log" }, { "ln", "\\ln" }, { "exp", "\\exp" },
	{ "grad", "\\grad" }, { "curl", "\\curl" }, { "div", "\\div" }, { "lap", "\\laplacian" },
	-- Blackboard bold
	{ "bbr", "\\mathbb{R}" }, { "bbq", "\\mathbb{Q}" }, { "bbh", "\\mathbb{H}" },
	{ "bbc", "\\mathbb{C}" }, { "bbz", "\\mathbb{Z}" }, { "bbn", "\\mathbb{N}" },
	{ "bb1", "\\mathbbm{1}", { priority = 2000 } }, { "bbe", "\\mathbb{E}" },
})

add("bb(%w)", fmta("\\mathbb{<>}", { cap(1, true) }), in_math, { regTrig = true, wordTrig = false })

m_fmt({
	{ "cv", "\\conv" },
	{ "bar", "\\bar{<>}", { i(1) } },
	{ "(%a)bar", "\\overline{<>}", { cap(1) }, { regTrig = true, wordTrig = false } },
	{ "ob", "\\overbrace{<>}^{<>}", { i(1), i(2) } },
	{ "td", "\\tilde{<>}", { i(1) } },
	{ "(\\%a+)~", "\\tilde{<>}", { cap(1) }, { regTrig = true, wordTrig = false } },
	{ "(%a)~", "\\tilde{<>}", { cap(1) }, { regTrig = true, wordTrig = false } },
	{ "dot", "\\dot{<>}", { i(1) } },
	{ "doo", "\\ddot{<>}", { i(1) }, { priority = 2000 } },
	{ "hat", "\\hat{<>}", { i(1) } },
	{ "vec", "\\vec{<>}", { i(1) } },
	{ "ring", "\\mathring{<>}", { i(1) }, { priority = 2000 } },
	{ "ub", "\\underbrace{<>}", { i(1) }, { priority = 2000 } },
})

add("vb", c(1, { sn(nil, { t("\\vb{"), i(1), t("}") }), sn(nil, { t("\\vb*{"), i(1), t("}") }) }), in_math)
add("vu", c(1, { sn(nil, { t("\\vu{"), i(1), t("}") }), sn(nil, { t("\\vu*{"), i(1), t("}") }) }), in_math)

m_fmt({
	{ "kk", "\\operatorname{ker}" },
	{ "deg", "\\operatorname{deg}" },
	{ "spp", "\\operatorname{supp}" },
	{ "imm", "\\operatorname{im}" },
	{ "tr", "\\tr" },
	{ "span", "\\operatorname{span}" },
	{ "aut", "\\Aut" },
	{ "gal", "\\Gal" },
	{ "rank", "\\rank" },
	{ "dim", "\\operatorname{dim}" },
	{ "det", "\\operatorname{det}" },
	{ "vol", "\\Vol" },
	{ "->", "\\xlongrightarrow{<>}", { i(1) } },
	{ "<-", "\\xlongleftarrow{<>}", { i(1) } },
	{ "--", "\\longleftrightarrow" },
	{ "min", "\\min" },
	{ "max", "\\max" },
	{ "sup", "\\sup", nil, { priority = 2000 } },
	{ "inf", "\\inf", nil, { priority = 2000 } },
	{ "//", "\\frac{<>}{<>}", { i(1), i(2) }, { wordTrig = false } },
	{ "dd", "\\d " },
})

add("sq", c(1, {
	sn(nil, { t("\\sqrt{"), i(1), t("}") }),
	sn(nil, { t("\\sqrt["), i(1), t("]{"), i(2), t("}") }),
}), in_math, { wordTrig = false })

m_fmt({
	{ "mod", "\\mod{<>}", { i(1) }, { wordTrig = false } },
	{ "bmod", "\\bmod{<>}", { i(1) }, { wordTrig = false, priority = 2000 } },
	{ "nmod", "\\nmod{<>}", { i(1) }, { wordTrig = false, priority = 2000 } },
	{ "pmod", "\\pmod{<>}", { i(1) }, { wordTrig = false, priority = 2000 } },
	{ "SI", "\\SI{<>}{<>}", { i(1), i(2) }, { wordTrig = false, priority = 2000 } },
	{ "cond", "\\cond(<>)", { i(1) }, { wordTrig = false, priority = 2000 } },
	{ "cqty", "\\complexqty{<>}{<>}", { i(1), i(2) }, { wordTrig = false, priority = 2000 } },
	{ "pr", "\\Pr", nil, { wordTrig = false } },
})

m_txt({
	{ "sch", "\\Sch" },
	{ "bv", "\\bigg\\vert", { priority = 2000 } },
	{ "\\psii", "\\psi_i", { priority = 3000 } },
	{ "\\varphii", "\\varphi_i", { priority = 3000 } },
	{ "\\psi~", "\\tilde{\\psi}", { priority = 3000 } },
	{ "\\varphi~;", "\\tilde{\\varphi}", { priority = 3000 } },
})
m_fmt({ { "ang", "\\angle " } })
m_txt({ { "ed", "\\ed" } })

---------------------------------------------------------------------------
-- 5. Environments & sections
---------------------------------------------------------------------------
add("mk", fmta("\\(<>\\)", { i(1) }), in_text)
add("dm", fmta("\\[\n  <>\n\\]", { i(1) }), in_text)
add("beg", fmta("\\begin{<>}[<>]\n  <>\n\\end{<>}", { i(1), i(2), i(0), rep(1) }), line_begin)
add("ben", fmta("\\begin{enumerate}[<>]\n  \\item <>\n\\end{enumerate}", { i(1, "(a)"), i(0) }), line_begin)
add("bit", fmta("\\begin{itemize}\n  \\item <>\n\\end{itemize}", { i(0) }), line_begin)
add("im", { t("\\item") }, in_item * line_begin)
add("case", fmta("\\begin{cases}\n  <>\n\\end{cases}", { i(0) }), in_math)
add("bal", fmta("\\begin{align*}\n  <>\n\\end{align*}", { i(0) }), in_text)
add("bcr", fmta("\\begin{center}\n  <>\n\\end{center}", { i(0) }), line_begin)
add("cha", fmta("\\chapter{<>}", { i(1) }), line_begin * in_text)
add("par", fmta("\\paragraph{<>}", { i(1) }), line_begin * in_text)
add("sec", c(1, {
	sn(nil, { t("\\section{"), i(1), t("}") }),
	sn(nil, { t("\\section*{"), i(1), t("}") }),
}), in_text * line_begin)
add("ssec", c(1, {
	sn(nil, { t("\\subsection{"), i(1), t("}") }),
	sn(nil, { t("\\subsection*{"), i(1), t("}") }),
}), in_text * line_begin)

---------------------------------------------------------------------------
-- 6. Matrices, derivatives & physics bra-ket
---------------------------------------------------------------------------
for _, m in ipairs({ { "bmat", "bmatrix" }, { "Bmat", "Bmatrix" }, { "pmat", "pmatrix" }, { "Vmat", "Vmatrix" } }) do
	add(m[1], fmta("\\begin{" .. m[2] .. "}\n  <>\n\\end{" .. m[2] .. "}", { i(0) }), in_math)
end

m_fmt({
	{ "II3", "\\begin{bmatrix}\n  1 & & \\\\\n  & 1 & \\\\\n  & & 1 \\\\\n\\end{bmatrix}", nil, { priority = 2000 } },
	{ "II4", "\\begin{bmatrix}\n  1 & & & \\\\\n  & 1 & & \\\\\n  & & 1 & \\\\\n  & & & 1 \\\\\n\\end{bmatrix}", nil, { priority = 2000 } },
	{ "II5", "\\begin{bmatrix}\n  1 & & & &\\\\\n  & 1 & & &\\\\\n  & & 1 & &\\\\\n  & & & 1 &\\\\\n  & & & & 1\\\\\n\\end{bmatrix}", nil, { priority = 2000 } },
	{ "II6", "\\begin{bmatrix}\n  1 & & & & &\\\\\n  & 1 & & & &\\\\\n  & & 1 & & &\\\\\n  & & & 1 & &\\\\\n  & & & & 1 &\\\\\n  & & & & & 1\\\\\n\\end{bmatrix}", nil, { priority = 2000 } },
})

add("pv", c(1, {
	sn(nil, { t("\\pdv{"), i(1), t("}{"), i(2), t("}") }),
	sn(nil, { t("\\pdv["), i(1), t("]{"), i(2), t("}{"), i(3), t("}") }),
}), in_math)

add("bra", fmta("\\bra{<>}", { i(1) }), in_math, { wordTrig = false, priority = 1000 })
add("ket", fmta("\\ket{<>}", { i(1) }), in_math, { wordTrig = false, priority = 1000 })
add("bk", c(1, {
	sn(nil, { t("\\braket{"), i(1), t("}{"), i(2), t("}") }),
	sn(nil, { t("\\braket{"), i(1), t("}{"), i(2), t("}{"), i(3), t("}") }),
}), in_math)
add("kb", fmta("\\dyad{<>}{<>}", { i(1), i(2) }), in_math)

m_fmt({
	{ "lrs", "{\\left( <> \\right)}", { i(1) } },
	{ "lrb", "{\\left\\{ <> \\right\\}}", { i(1) } },
	{ "lrm", "{\\left[ <> \\right]}", { i(1) } },
}, { wordTrig = false, priority = 1000 })
add("vab", c(1, {
	sn(nil, { t("\\|"), i(1), t("\\|") }),
	sn(nil, { t("\\left|"), i(1), t("\\right|") }),
}), in_math, { wordTrig = false, priority = 1000 })
add("lr<", fmta("\\left\\langle <> \\right\\rangle", { i(1) }), in_math, { wordTrig = false, priority = 1000 })

---------------------------------------------------------------------------
-- 7. Auto-subscripts, fractions, limits, sums & integrals
---------------------------------------------------------------------------
m_fmt({
	{ "([%a%)%]%}])(%d)", "<>_<>", { cap(1), cap(2) } },
	{ "([%a%)%]%}])_(%d)(%d)", "<>_{<><>}", { cap(1), cap(2), cap(3) } },
	{ "([%a%)%]%}])(%a)%2", "<>_<>", { cap(1), cap(2) }, { priority = 100 } },
	{ "([%a%)%]%}])_(%a)(%a)%3", "<>_{<><>}", { cap(1), cap(2), cap(3) }, { priority = 2000 } },
	{ "(%d+)/", "\\frac{<>}{<>}", { cap(1), i(1) }, { priority = 100 } },
	{ "(%a)/", "\\frac{<>}{<>}", { cap(1), i(1) }, { priority = 100 } },
	{ "%((.+)%)/", "\\frac{<>}{<>}", { cap(1), i(1) } },
	{ "(\\%a+)/", "\\frac{<>}{<>}", { cap(1), i(1) }, { priority = 2000 } },
	{ "(\\%a+%{%a+%})/", "\\frac{<>}{<>}", { cap(1), i(1) }, { priority = 3000 } },
	{ "lim", "\\lim_{<>}", { i(1) } },
	{ "lsup", "\\limsup_{<>}", { i(1) }, { priority = 2000 } },
	{ "linf", "\\liminf_{<>}", { i(1) } },
}, { regTrig = true, wordTrig = false })

add("sum", c(1, { sn(nil, { t("\\sum_{"), i(1, "n=1"), t("}^{"), i(2, "\\infty"), t("} ") }) }), in_math)
add("pd", c(1, {
	sn(nil, { t("\\prod_{"), i(1), t("} ") }),
	sn(nil, { t("\\prod_{"), i(1), t("}^{"), i(2), t("} ") }),
}), in_math)

m_fmt({
	{ "bot", "\\bigotimes_{<>}^{<>}", { i(1), i(2) }, { priority = 2000 } },
	{ "bcap", "\\bigcap_{<>}^{<>}", { i(1), i(2) }, { priority = 2000 } },
	{ "bcup", "\\bigcup_{<>}^{<>}", { i(1), i(2) }, { priority = 2000 } },
	{ "int", "\\int_{<>}^{<>} <> \\d <>", { i(1), i(2), i(3), i(4) } },
	{ "oint", "\\oint_{<>}^{<>} <> \\d <>", { i(1), i(2), i(3), i(4) }, { priority = 2000 } },
	{ "2int", "\\int_{<>}^{<>}\\int_{<>}^{<>} <> \\d <>\\d <>", { i(1), i(2), i(3), i(4), i(5), i(6), i(7) }, { priority = 2000 } },
	{ "iint", "\\iint_{<>}^{<>} <> \\d <>", { i(1, "-\\infty"), i(2, "\\infty"), i(3), i(4) }, { priority = 2000 } },
	{ "lint", "\\int_{<>} <> \\d <>", { i(1, "\\infty"), i(2), i(3) }, { priority = 2000 } },
}, { regTrig = true, wordTrig = false })

return out
