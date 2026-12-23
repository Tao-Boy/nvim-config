local M = {}

local proxy_prefix = "https://gh-proxy.org/github.com/"

---@param repo string owner/repository
---@return string
function M.source(repo)
	assert(repo:match("^[%w_.-]+/[%w_.-]+$"), "invalid GitHub repository: " .. tostring(repo))
	return proxy_prefix .. repo
end

---@param url string
---@return string
function M.proxy_url(url)
	return (url:gsub("^https://github%.com/", proxy_prefix, 1))
end

return M
