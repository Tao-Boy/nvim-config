local M = {}

local proxy_prefix = "https://gh-proxy.org/"

---@param repo string owner/repository
---@return string
function M.source(repo)
	assert(repo:match("^[%w_.-]+/[%w_.-]+$"), "invalid GitHub repository: " .. tostring(repo))
	return proxy_prefix .. "https://github.com/" .. repo
end

return M
