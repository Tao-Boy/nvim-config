-- Native Tree-sitter highlighting, folding, and node-based textobjects.
local M = {}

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
	"yaml",
}

local cache = {} ---@type table<string, {highlights: boolean, folds: boolean}>

function M.clear_cache()
	cache = {}
end

local function has_query(lang, name)
	local ok, query = pcall(vim.treesitter.query.get, lang, name)
	return ok and query ~= nil
end

local function capabilities(lang)
	if not cache[lang] then
		local ok, added = pcall(vim.treesitter.language.add, lang)
		local hl = ok and added and has_query(lang, "highlights") or false
		cache[lang] = { highlights = hl, folds = hl and has_query(lang, "folds") or false }
	end
	return cache[lang]
end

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

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("user.treesitter", { clear = true }),
	desc = "Start native treesitter",
	callback = function(ev)
		local bt = vim.bo[ev.buf].buftype
		if bt == "" or bt == "acwrite" then
			M.attach(ev.buf)
		end
	end,
})

-- Node-type textobjects (zero extra query files)
local objects = {
	f = { "function", "method", "lambda", "closure", "arrow_function" },
	c = { "^class", "^struct", "^impl_item", "^trait_item", "^enum_item", "^enum_specifier", "^union", "^interface" },
	i = { "^if_", "conditional", "ternary", "^switch", "^match_expression", "^case_statement" },
	l = { "^for_", "^while_", "^loop_expression", "^do_statement", "^repeat_statement" },
	r = { "^return_" },
}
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
local param_lists = {
	"parameters",
	"parameter_list",
	"arguments",
	"argument_list",
	"type_arguments",
	"type_parameters",
}

local function matches(node_type, patterns)
	for _, p in ipairs(patterns) do
		if node_type:find(p) then
			return true
		end
	end
	return false
end

local function find_target(node, key)
	while node do
		local t = node:type()
		if key == "a" then
			local parent = node:parent()
			if parent and node:named() and matches(parent:type(), param_lists) then
				return node
			end
		elseif matches(t, objects[key]) and not matches(t, excluded) then
			return node
		end
		node = node:parent()
	end
end

local function inner_range(node)
	local body = node:field("body")[1] or node:field("consequence")[1] or node
	local count = body:named_child_count()
	if count == 0 then
		return body:range()
	end
	local first, last = body:named_child(0), body:named_child(count - 1)
	if not first or not last then
		return body:range()
	end
	local sr, sc = first:range()
	local _, _, er, ec = last:range()
	return sr, sc, er, ec
end

local function outer_param_range(node)
	local sr, sc, er, ec = node:range()
	local next_sib, prev_sib = node:next_sibling(), node:prev_sibling()
	if next_sib and next_sib:type() == "," then
		local after = next_sib:next_named_sibling()
		if after then
			er, ec = after:start()
		else
			_, _, er, ec = next_sib:range()
		end
	elseif prev_sib and prev_sib:type() == "," then
		local before = prev_sib:prev_named_sibling()
		if before then
			_, _, sr, sc = before:range()
		else
			sr, sc = prev_sib:start()
		end
	end
	return sr, sc, er, ec
end

local function select_range(sr, sc, er, ec)
	local max_row = math.max(vim.api.nvim_buf_line_count(0) - 1, 0)
	sr, er = math.min(sr, max_row), math.min(er, max_row)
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
		node = ok and node and find_target(node, key)
		if not node then
			return
		end
		if key == "a" then
			select_range(inner and node:range() or outer_param_range(node))
		else
			select_range(inner and inner_range(node) or node:range())
		end
	end
end

for key, name in pairs({ f = "function", c = "class", a = "parameter", i = "conditional", l = "loop", r = "return" }) do
	vim.keymap.set({ "x", "o" }, "a" .. key, textobject(key, false), { desc = "around " .. name })
	vim.keymap.set({ "x", "o" }, "i" .. key, textobject(key, true), { desc = "inside " .. name })
end

return M
