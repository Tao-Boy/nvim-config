local group = vim.api.nvim_create_augroup("user.autocmds", { clear = true })
local function autocmd(event, opts)
	opts.group = group
	vim.api.nvim_create_autocmd(event, opts)
end

autocmd("FileType", {
	desc = "Disable automatic comment continuation across all filetypes",
	callback = function()
		vim.opt_local.formatoptions:remove({ "r", "o" })
	end,
})

autocmd("FileType", {
	desc = "Soft wrap for prose filetypes",
	pattern = { "markdown", "markdown.mdx", "tex" },
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.linebreak = true
	end,
})

autocmd("TextYankPost", {
	desc = "Highlight yanked text",
	callback = function()
		vim.hl.on_yank()
	end,
})

autocmd("FileType", {
	desc = "Close utility windows with q",
	pattern = { "help", "qf", "man", "checkhealth", "notify", "lspinfo" },
	callback = function(args)
		vim.bo[args.buf].buflisted = false
		vim.keymap.set(
			"n",
			"q",
			"<Cmd>close<CR>",
			{ buffer = args.buf, silent = true, nowait = true, desc = "Close window" }
		)
	end,
})

autocmd("VimResized", {
	desc = "Keep splits balanced when terminal resizes",
	callback = function()
		local current_tab = vim.fn.tabpagenr()
		vim.cmd("tabdo wincmd =")
		vim.cmd("tabnext " .. current_tab)
	end,
})

autocmd("BufReadPost", {
	desc = "Restore last cursor position when reopening a file",
	callback = function(args)
		local exclude = { gitcommit = true, gitrebase = true, help = true, qf = true }
		local buf = args.buf
		if exclude[vim.bo[buf].filetype] or vim.bo[buf].buftype ~= "" then
			return
		end
		local mark = vim.api.nvim_buf_get_mark(buf, '"')
		local line_count = vim.api.nvim_buf_line_count(buf)
		if mark[1] > 0 and mark[1] <= line_count then
			pcall(vim.api.nvim_win_set_cursor, 0, mark)
		end
	end,
})

autocmd("BufWritePre", {
	desc = "Create missing parent directories before saving a file",
	callback = function(args)
		if args.match:match("^%w%w+:[\\/][\\/]") then
			return
		end
		local file = vim.uv.fs_realpath(args.match) or args.match
		vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
	end,
})

-- Temporarily hide diagnostics while jumping through snippet placeholders without
-- clobbering manual diagnostic toggles or running on every Insert->Normal exit.
local diag_disabled_by_select = false
autocmd("ModeChanged", {
	desc = "Hide diagnostics while jumping through snippet placeholders",
	pattern = "*:s",
	callback = function()
		if vim.diagnostic.is_enabled() then
			diag_disabled_by_select = true
			vim.diagnostic.enable(false)
		end
	end,
})
autocmd("ModeChanged", {
	desc = "Restore diagnostics after select mode",
	pattern = "[is]:n",
	callback = function()
		if diag_disabled_by_select then
			diag_disabled_by_select = false
			vim.diagnostic.enable(true)
		end
	end,
})

-- Sync terminal background with Normal only when Normal actually has an opaque bg
local osc11_sent = false
autocmd({ "UIEnter", "ColorScheme" }, {
	desc = "Sync terminal background with Normal when opaque",
	callback = function()
		local bg = vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg
		if bg then
			osc11_sent = true
			vim.api.nvim_ui_send(string.format("\027]11;#%06x\027\\", bg))
		end
	end,
})
autocmd("UILeave", {
	desc = "Reset terminal background if OSC 11 was sent",
	callback = function()
		if osc11_sent then
			vim.api.nvim_ui_send("\027]111\027\\")
		end
	end,
})
