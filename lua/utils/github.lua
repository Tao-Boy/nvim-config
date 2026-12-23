local M = {}

local default_proxy = "https://v4.gh-proxy.org/github.com/"
local direct_prefix = "https://github.com/"

local function get_prefix()
	local env_proxy = vim.env.NVIM_GITHUB_PROXY
	if not env_proxy or env_proxy == "" then
		return default_proxy
	end
	if env_proxy == "0" or env_proxy == "false" or env_proxy == "direct" or env_proxy == "none" then
		return direct_prefix
	end
	return env_proxy:sub(-1) == "/" and env_proxy or (env_proxy .. "/")
end

---@param repo string owner/repository
---@return string
function M.source(repo)
	assert(repo:match("^[%w_.-]+/[%w_.-]+$"), "invalid GitHub repository: " .. tostring(repo))
	return get_prefix() .. repo
end

---@return string
function M.url_format()
	return get_prefix() .. "%s.git"
end

---@param url string
---@return string
function M.proxy_url(url)
	return (url:gsub("^https://github%.com/", get_prefix(), 1))
end

return M
