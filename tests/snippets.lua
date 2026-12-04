-- Run from the configuration root: nvim --headless --clean -l tests/snippets.lua
local child = vim.fn.jobstart({ vim.v.progpath, "--headless", "--embed", "--clean", "-n" }, { rpc = true })
local function rpc(method, ...)
	return vim.rpcrequest(child, method, ...)
end
local function lua(code, ...)
	return rpc("nvim_exec_lua", code, { ... })
end
local function keys(input)
	rpc("nvim_input", input)
	rpc("nvim_eval", "1") -- process pending input before inspecting the buffer
end
local function buffer(ft, lines)
	keys("<Esc>")
	lua(
		[[
		local ft, lines = ...
		vim.cmd.enew({ bang = true })
		vim.bo.filetype = ft
		vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
		require("snippets").attach(vim.api.nvim_get_current_buf(), ft)
	]],
		ft,
		lines or { "" }
	)
end
local function expect(...)
	local actual = rpc("nvim_buf_get_lines", 0, 0, -1, false)
	assert(vim.deep_equal(actual, { ... }), vim.inspect(actual) .. " expected " .. vim.inspect({ ... }))
	assert(lua("return vim.v.errmsg") == "", lua("return vim.v.errmsg"))
end

local function run()
	lua([[vim.opt.rtp:prepend(...); vim.o.expandtab = true]], vim.fn.getcwd())
	buffer("markdown")
	keys("i;a and mk;a+x12<Tab>!")
	expect([[;a and $\alpha+x_{12}$!]])

	buffer("markdown")
	keys("imk//sq<C-h>3<Tab>x<Tab><Tab>y<Tab><Tab>.")
	expect([[$\frac{\sqrt[3]{x}}{y}$.]])

	buffer("markdown")
	keys("ilnk")
	assert(rpc("nvim_get_mode").mode == "s")
	keys("name<Tab>target<S-Tab>other<Tab><Tab>!")
	expect("[other](target)!")

	buffer("markdown", { "$(a)+(b(c))$" })
	keys("i<End><Left>/z<Tab>")
	expect([[$(a)+\frac{b(c)}{z}$]])

	buffer("markdown", { [[$(\$1)$]] })
	keys("i<End><Left>/")
	expect([[$\frac{\$1}{}$]])

	buffer("markdown")
	keys("i  h2Heading")
	expect("  ## Heading")
	buffer("markdown")
	keys("ia h2")
	expect("a h2")

	buffer("markdown")
	keys("idmx12")
	expect("$$", "x_{12}", "$$")
	buffer("markdown", { "Example `$;a$` and \\$5" })
	keys("A ;a")
	expect("Example `$;a$` and \\$5 ;a")
	buffer("markdown", { "```", "$", "```" })
	keys("ji<End>;a")
	expect("```", "$;a", "```")

	buffer("markdown", { "Price: $5", "" })
	keys("jA;a")
	expect("Price: $5", ";a")
	buffer("markdown")
	keys("imkmto bbr x~<Tab>")
	expect([[$\mapsto \mathbb{R} \tilde{x}$]])

	buffer("typst")
	keys("imk;a x12<Tab>!")
	expect("$alpha x_(12)$!")
	buffer("typst")
	keys("idm;a")
	expect("$", "  alpha", "$")

	buffer("markdown")
	keys("imksqx<C-h>3<C-h><Tab><Tab>!")
	expect([[$\sqrt{x}$!]])
	buffer("markdown")
	keys("imk;a<Esc>u")
	expect("")
	keys("<C-r>")
	expect([[$\alpha$]])
	buffer("markdown")
	keys("iabc<C-h>")
	expect("ab")

	-- Line-start TeX rules can run without a syntax plugin in this clean instance.
	buffer("tex")
	keys("ibegtable")
	expect("\\begin{table}[]", "  ", "\\end{table}")
	keys("<Tab>q<Tab>x")
	expect("\\begin{table}[q]", "  x", "\\end{table}")
	buffer("tex")
	keys("ibegtable<Esc>")
	expect("\\begin{table}[]", "  ", "\\end{table}")

	-- Native LSP snippets use the same navigation keys.
	buffer("markdown")
	keys("i")
	lua([[vim.snippet.expand("call($1, $2)$0")]])
	keys("a<Tab>b<Tab>!")
	expect("call(a, b)!")
	buffer("markdown")
	keys("imk")
	lua([[vim.snippet.expand("f($1,$2)")]])
	keys("1<Tab>2<Tab><Tab>!")
	expect("$f(1,2)$!")
end

local ok, err = xpcall(run, debug.traceback)
vim.fn.jobstop(child)
assert(ok, err)
print("Snippet editing checks passed")
