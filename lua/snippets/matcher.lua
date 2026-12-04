-- Entries are { trigger, body, ... }. The default is a word-boundary trigger
-- in math. Set inside = true for suffixes, or scope for text/line conditions.
-- A list of bodies provides variants for Ctrl-H.
--
-- Catalogs are compiled once per filetype. A bucket contains only rules that
-- can end in the typed byte, and its width bounds the buffer text we request.
local M = {}
local indexes = {}
local letters = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
local digits = "0123456789"
local atom = "([%a%)%]%}])"

local function suffix(keys, width, pattern)
	return {
		keys = keys,
		width = width,
		find = function(s)
			return s:find(pattern .. "$", math.max(1, #s - width + 1))
		end,
	}
end

-- Search unbounded operands from the cursor backwards. Anchoring avoids
-- retrying a greedy pattern at every column of a long line.
local function operand(key, reversed, strip_parens)
	return {
		keys = key,
		width = math.huge,
		reverse = true,
		find = function(s)
			local value = s:match(reversed)
			if value and (not strip_parens or #value > 2) then
				local capture = strip_parens and value:sub(2, -2) or value
				return #s - #value, #s, capture:reverse()
			end
		end,
	}
end

local patterns = {
	blackboard = suffix(letters .. digits, 3, "bb(%w)"),
	letter_bar = suffix("r", 4, "(%a)bar"),
	letter_tilde = suffix("~", 2, "(%a)~"),
	command_tilde = operand("~", "^~(%a+\\)"),
	digit_subscript = suffix(digits, 2, atom .. "(%d)"),
	extend_digits = suffix(digits, 4, atom .. "_(%d)(%d)"),
	letter_subscript = suffix(letters, 3, atom .. "(%a)%2"),
	extend_letters = suffix(letters, 5, atom .. "_(%a)(%a)%3"),
	letter_fraction = suffix("/", 2, "(%a)/"),
	number_fraction = operand("/", "^/(%d+)"),
	command_fraction = operand("/", "^/(%a+\\)"),
	group_fraction = operand("/", "^/(%b)()", true),
	argument_fraction = operand("/", "^/(%}%a+%{%a+\\)"),
}

function M.index(ft)
	if indexes[ft] then
		return indexes[ft]
	end
	local buckets = {}
	local function add(rules)
		for _, rule in ipairs(rules) do
			local trigger = rule[1]
			local pattern = rule.pattern and assert(patterns[trigger], trigger)
			local width = pattern and pattern.width or #trigger
			local keys = pattern and pattern.keys or trigger:sub(-1)
			for key in keys:gmatch(".") do
				local bucket = buckets[key] or { width = 0, literals = {}, lengths = {}, patterns = {} }
				buckets[key] = bucket
				if pattern then
					table.insert(bucket.patterns, rule)
				else
					if not bucket.literals[width] then
						bucket.literals[width] = {}
						table.insert(bucket.lengths, width)
					end
					local same_length = bucket.literals[width]
					same_length[trigger] = same_length[trigger] or {}
					table.insert(same_length[trigger], rule)
				end
				bucket.width = math.max(bucket.width, width)
			end
		end
	end
	if ft ~= "typst" then
		add(require("snippets.catalog.latex"))
	end
	add(require("snippets.catalog." .. ft))
	indexes[ft] = buckets
	return buckets
end

-- s ends at the cursor. allowed() is called only for a trigger that matches.
-- Compare priority, then matched byte length. An equally specific literal
-- wins over a pattern. Identical literal triggers retain catalog order.
function M.match(bucket, s, allowed)
	local best, first, captures, reversed
	local priority = -math.huge
	local function consider(rule, start, a, b, c)
		local rank = rule.priority or 1000
		if (rank > priority or rank == priority and start < first) and allowed(rule.scope or "math", start) then
			best, first, priority = rule, start, rank
			captures = a and { a, b, c } or nil
		end
	end
	for _, width in ipairs(bucket.lengths) do
		local matches = bucket.literals[width][s:sub(-width)]
		if matches then
			local start = #s - width + 1
			for _, rule in ipairs(matches) do
				if rule.inside or start == 1 or not s:sub(start - 1, start - 1):match("[%w_]") then
					consider(rule, start)
				end
			end
		end
	end
	for _, rule in ipairs(bucket.patterns) do
		if (rule.priority or 1000) >= priority then
			local pattern = patterns[rule[1]]
			if pattern.reverse and not reversed then
				reversed = s:reverse()
			end
			local start, _, a, b, c = pattern.find(pattern.reverse and reversed or s)
			if start then
				consider(rule, start, a, b, c)
			end
		end
	end
	return best, first, captures
end

return M
