local github = require("utils.github")
local treesitter = require("config.treesitter")

local specs = {}
for _, grammar in ipairs(treesitter.grammars) do
	specs[#specs + 1] = {
		github.source(grammar.repo),
		name = grammar.name,
		build = function(plugin)
			treesitter.build(grammar.lang, plugin.path)
		end,
	}
end

return specs
