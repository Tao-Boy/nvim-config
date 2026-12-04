-- $1 is an editable field, ${1:text} supplies its initial value, $0 is the
-- exit position. Repeated numbers mirror the first occurrence. Captured input
-- is appended as literal text so a numerator containing "$1" stays intact.
local M = {}

function M.render(body, captures, values, indent)
	local lines, fields = { "" }, {}
	local function append(text)
		local parts = vim.split(text, "\n", { plain = true })
		lines[#lines] = lines[#lines] .. parts[1]
		for n = 2, #parts do
			lines[#lines + 1] = parts[n]
		end
	end
	local function field(id, default)
		local row, col = #lines - 1, #lines[#lines]
		append(values[id] or default or "")
		fields[#fields + 1] = { id = id, row, col, #lines - 1, #lines[#lines] }
	end

	local from = 1
	while from <= #body do
		local pos = body:find("[$%%]", from) or #body + 1
		append((body:sub(from, pos - 1):gsub("\n", "\n" .. indent)))
		if pos > #body then
			break
		end
		local symbol = body:sub(pos, pos)
		local id, default, next_pos
		if symbol == "$" then
			id, next_pos = body:match("^%$(%d+)()", pos)
			if not id then
				id, default, next_pos = body:match("^%${(%d+):([^}]*)}()", pos)
			end
		end
		if id then
			field(tonumber(id), default)
		elseif symbol == "%" and captures then
			local name = body:sub(pos + 1, pos + 1)
			local value = name == "U" and captures[1]:upper() or captures[tonumber(name)]
			if value then
				append(value)
				next_pos = pos + 2
			else
				append(symbol)
			end
		else
			append(symbol)
		end
		from = next_pos or pos + 1
	end
	return lines, fields
end

return M
