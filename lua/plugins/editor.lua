local github = require("utils.github")

local function is_dir(name)
	return name ~= "" and not name:find("^%w+://") and vim.fn.isdirectory(name) == 1
end

local has_dir_arg = false
for _, arg in ipairs(vim.fn.argv()) do
	if is_dir(arg) then
		has_dir_arg = true
		break
	end
end

-- If a directory is opened later in a session (e.g. `:e some_dir`), delegate to Oil.
vim.api.nvim_create_autocmd("BufEnter", {
	group = vim.api.nvim_create_augroup("user.oil", { clear = true }),
	callback = function(ev)
		if is_dir(ev.file) then
			local dir = ev.file
			vim.schedule(function()
				if vim.api.nvim_buf_is_valid(ev.buf) and vim.api.nvim_get_current_buf() == ev.buf then
					vim.cmd.Oil(vim.fn.fnameescape(dir))
				end
			end)
		end
	end,
})

return {
	{
		github.source("folke/flash.nvim"),
		main = "flash",
		keys = {
			{
				",",
				function()
					require("flash").jump()
				end,
				mode = { "n", "x", "o" },
				desc = "Flash",
			},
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
		main = "oil",
		lazy = not has_dir_arg,
		cmd = "Oil",
		keys = {
			{
				"-",
				function()
					require("oil").open_float()
				end,
				desc = "Open parent directory",
			},
		},
		opts = {
			watch_for_changes = true,
			view_options = { show_hidden = true },
			cleanup_delay_ms = false,
			float = { max_width = 0.6 },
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
		},
	},
	{
		github.source("hedyhli/outline.nvim"),
		main = "outline",
		cmd = { "Outline", "OutlineOpen" },
		keys = {
			{ "<leader>o", "<Cmd>Outline<CR>", desc = "Outline" },
		},
		opts = {
			preview_window = { live = true, border = "rounded" },
		},
	},
	{
		github.source("akinsho/toggleterm.nvim"),
		main = "toggleterm",
		cmd = { "ToggleTerm", "TermExec" },
		keys = {
			{ [[<C-\>]], "<Cmd>ToggleTerm<CR>", mode = { "n", "t" }, desc = "Toggle Terminal" },
		},
		opts = {
			size = function(term)
				if term.direction == "horizontal" then
					return 15
				elseif term.direction == "vertical" then
					return math.floor(vim.o.columns * 0.4)
				end
			end,
			direction = "float",
			float_opts = { border = "rounded", winblend = 20, title_pos = "center" },
		},
	},
	{
		github.source("windwp/nvim-autopairs"),
		main = "nvim-autopairs",
		event = "InsertEnter",
		opts = {},
	},
}
