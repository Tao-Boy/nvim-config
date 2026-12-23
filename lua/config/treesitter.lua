-- Tree-sitter highlighting and folding use Neovim's native APIs.
-- nvim-treesitter supplies the parser binaries and language queries.
local M = {}

-- Keep this list in sync with the languages used by the configuration.
M.languages = {
	"bash",
	"cpp",
	"css",
	"html",
	"json",
	"nix",
	"python",
	"rust",
	"toml",
	"typst",
	"yaml",
}

local function has_query(lang, name)
	local ok, query = pcall(vim.treesitter.query.get, lang, name)
	return ok and query ~= nil
end

local predicates_added = false
-- Per-language capability cache. Filetypes without a parser do not repeatedly search
-- the runtimepath on every FileType event.
local cache = {} ---@type table<string, {highlights: boolean, folds: boolean}>

local function capabilities(lang)
	if not cache[lang] then
		if not predicates_added then
			predicates_added = true
			-- Some upstream queries use #is-not? local.
			vim.treesitter.query.add_predicate("is-not?", function()
				return true
			end, { force = true })
		end
		local ok, parser_added = pcall(vim.treesitter.language.add, lang)
		local highlights = ok and parser_added and has_query(lang, "highlights") or false
		cache[lang] = { highlights = highlights, folds = highlights and has_query(lang, "folds") or false }
	end
	return cache[lang]
end

--- Start treesitter highlighting and folding for `buf` when possible.
---@param buf integer
function M.attach(buf)
	local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
	local caps = lang and capabilities(lang)
	if not caps or not caps.highlights then
		return
	end
	if not vim.treesitter.highlighter.active[buf] then
		vim.treesitter.start(buf, lang)
	end
	if caps.folds then
		for _, win in ipairs(vim.fn.win_findbuf(buf)) do
			vim.wo[win][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
		end
	end
end

local group = vim.api.nvim_create_augroup("user.treesitter", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
	group = group,
	desc = "Start treesitter",
	callback = function(ev)
		-- Only file buffers. Scratch/plugin buffers either have no parser or start
		-- treesitter themselves, such as markdown and help ftplugins.
		local bt = vim.bo[ev.buf].buftype
		if bt == "" or bt == "acwrite" then
			M.attach(ev.buf)
		end
	end,
})

---------------------------------------------------------------------------
-- Textobjects (node-type based, no queries needed)
---------------------------------------------------------------------------

local objects = {
	f = { "function", "method", "lambda", "closure", "arrow_function" },
	c = { "^class", "^struct", "^impl_item", "^trait_item", "^enum_item", "^enum_specifier", "^union", "^interface" },
	i = { "^if_", "conditional", "ternary", "^switch", "^match_expression", "^case_statement" },
	l = { "^for_", "^while_", "^loop_expression", "^do_statement", "^repeat_statement" },
	r = { "^return_" },
}
-- Node types that merely *mention* one of the above (`function_call`, `class_body`, ...)
local excluded = {
	"call",
	"invocation",
	"parameter",
	"argument",
	"signature",
	"declarator",
	"capture",
	"reference",
	"identifier",
	"name",
	"body",
	"list",
	"heritage",
	"type",
	"pointer",
}
local lists = { "parameters", "parameter_list", "arguments", "argument_list", "type_arguments", "type_parameters" }

local function matches(type, patterns)
	for _, p in ipairs(patterns) do
		if type:find(p) then
			return true
		end
	end
	return false
end

local function find(node, key)
	while node do
		local type = node:type()
		if key == "a" then
			local parent = node:parent()
			if parent and node:named() and matches(parent:type(), lists) then
				return node
			end
		elseif matches(type, objects[key]) and not matches(type, excluded) then
			return node
		end
		node = node:parent()
	end
end

---@return integer, integer, integer, integer
local function inner_range(node)
	local body = node:field("body")[1] or node:field("consequence")[1] or node
	local first, last = body:named_child(0), body:named_child(body:named_child_count() - 1)
	if not first then
		return body:range()
	end
	local sr, sc = first:range()
	local _, _, er, ec = last:range()
	return sr, sc, er, ec
end

---@return integer, integer, integer, integer
local function outer_param_range(node)
	local sr, sc, er, ec = node:range()
	local next, prev = node:next_sibling(), node:prev_sibling()
	if next and next:type() == "," then
		local after = next:next_named_sibling()
		if after then
			er, ec = after:start()
		else
			_, _, er, ec = next:range()
		end
	elseif prev and prev:type() == "," then
		local before = prev:prev_named_sibling()
		if before then
			_, _, sr, sc = before:range()
		else
			sr, sc = prev:start()
		end
	end
	return sr, sc, er, ec
end

local function select_range(sr, sc, er, ec)
	-- treesitter ranges are end-exclusive
	if ec == 0 and er > sr then
		er = er - 1
		ec = #vim.fn.getline(er + 1)
	end
	ec = math.max(ec - 1, 0)
	if vim.fn.mode() ~= "v" then
		vim.cmd("normal! v")
	end
	vim.api.nvim_win_set_cursor(0, { sr + 1, sc })
	vim.cmd("normal! o")
	vim.api.nvim_win_set_cursor(0, { er + 1, ec })
end

local function textobject(key, inner)
	return function()
		local ok, node = pcall(vim.treesitter.get_node, { ignore_injections = false })
		node = ok and node and find(node, key)
		if not node then
			return
		end
		if key == "a" then
			if inner then
				select_range(node:range())
			else
				select_range(outer_param_range(node))
			end
		elseif inner then
			select_range(inner_range(node))
		else
			select_range(node:range())
		end
	end
end

for key, name in pairs({ f = "function", c = "class", a = "parameter", i = "conditional", l = "loop", r = "return" }) do
	vim.keymap.set({ "x", "o" }, "a" .. key, textobject(key, false), { desc = "around " .. name })
	vim.keymap.set({ "x", "o" }, "i" .. key, textobject(key, true), { desc = "inside " .. name })
end

return M
