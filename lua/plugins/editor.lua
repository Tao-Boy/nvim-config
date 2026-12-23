local github = require("utils.github")

local oil_options = {
	watch_for_changes = true,
	view_options = { show_hidden = true },
	cleanup_delay_ms = false,
	float = { max_width = math.floor(vim.o.columns * 0.6) },
	preview = { border = "rounded" },
	progress = { border = "rounded" },
	keymaps = {
		["<C-s>"] = false,
		["<C-h>"] = false,
		["<C-l>"] = false,
		["<C-p>"] = "actions.preview",
		["<CR>"] = "actions.select",
		["<BS>"] = "actions.parent",
		["-"] = "actions.close",
	},
}

local oil_ready = false
local function is_dir(name)
	return name ~= "" and not name:find("^%w+://") and vim.fn.isdirectory(name) == 1
end

local function setup_oil()
	if oil_ready then
		return
	end
	require("oil").setup(oil_options)
	oil_ready = true
end

-- Load oil when a directory is opened directly (for example, `nvim .`).
vim.api.nvim_create_autocmd("BufEnter", {
	group = vim.api.nvim_create_augroup("user.oil", { clear = true }),
	callback = function(ev)
		if is_dir(ev.file) then
			setup_oil()
		end
	end,
})

return {
	{
		github.source("folke/flash.nvim"),
		keys = {
			{ ",", function() require("flash").jump() end, mode = { "n", "x", "o" }, desc = "Flash" },
		},
		opts = {
			labels = "asdfghjklqwertyuiopzxcvbnm",
			remote = { remote_op = { restore = true, motion = true } },
			label = { uppercase = false },
			modes = {
				char = { enabled = false },
				treesitter = { highlight = { backdrop = true } },
			},
		},
	},
	{
		github.source("stevearc/oil.nvim"),
		cmd = "Oil",
		keys = {
			{ "-", function()
				setup_oil()
				require("oil").open_float()
			end, desc = "Open parent directory" },
		},
		config = function()
			setup_oil()
		end,
	},
	{
		github.source("hedyhli/outline.nvim"),
		keys = {
			{ "<leader>o", function()
				if vim.fn.exists(":Outline") == 0 then
					require("outline").setup({ preview_window = { live = true, border = "rounded" } })
				end
				vim.cmd.Outline()
			end, desc = "Outline" },
		},
	},
	{
		github.source("akinsho/toggleterm.nvim"),
		cmd = { "ToggleTerm", "TermExec" },
		keys = {
			{ [[<C-\>]], "<cmd>ToggleTerm<CR>", mode = { "n", "i", "t" }, desc = "Toggle Terminal" },
		},
		opts = {
			size = function(term)
				if term.direction == "horizontal" then
					return 15
				elseif term.direction == "vertical" then
					return math.floor(vim.o.columns * 0.4)
				end
			end,
			open_mapping = [[<C-\>]],
			direction = "float",
			float_opts = { border = "rounded", winblend = 20, title_pos = "center" },
		},
	},
	{
		github.source("windwp/nvim-autopairs"),
		event = { "InsertEnter", "CmdlineEnter" },
		opts = {},
	},
}
