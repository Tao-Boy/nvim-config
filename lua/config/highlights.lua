-- Transparent backgrounds and custom highlight groups, re-applied after every :colorscheme.
local set_hl = vim.api.nvim_set_hl

local rainbow = {
	RainbowRed = "#E06C75",
	RainbowYellow = "#E5C07B",
	RainbowBlue = "#61AFEF",
	RainbowOrange = "#D19A66",
	RainbowGreen = "#98C379",
	RainbowViolet = "#C678DD",
	RainbowCyan = "#56B6C2",
}

local transparent_groups = {
	"Normal",
	"NormalFloat",
	"FloatBorder",
	"Pmenu",
	"StatusLine",
	"TabLineFill",
	"SignColumn",
	"CursorLine",
	"WinBar",
	"WinBarNC",
}

local function clear_bg(name)
	local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
	hl.bg, hl.ctermbg = nil, nil
	set_hl(0, name, hl)
end

local function apply()
	for name, fg in pairs(rainbow) do
		set_hl(0, name, { fg = fg })
	end

	set_hl(0, "WinSeparator", { fg = "#878787" })
	for _, group in ipairs(transparent_groups) do
		clear_bg(group)
	end

	set_hl(0, "StatusLineNC", { link = "StatusLine" })
	set_hl(0, "StatusLineTerm", { link = "StatusLine" })
	set_hl(0, "StatusLineTermNC", { link = "StatusLine" })
	set_hl(0, "CursorLineNr", { fg = "#ff9e64", bold = true })
	set_hl(0, "FoldColumn", { fg = "#ffffff", bg = "NONE", bold = true })
end

apply()
vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("user.highlights", { clear = true }),
	callback = apply,
})
