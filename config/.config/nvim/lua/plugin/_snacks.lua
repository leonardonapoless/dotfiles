local indent_ignore = {
	markdown = true,
	oil = true,
	help = true,
	["neo-tree"] = true,
	trouble = true,
	lazy = true,
	mason = true,
	snacks_dashboard = true,
}

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("user_snacks_indent", { clear = true }),
	callback = function(args)
		if indent_ignore[vim.bo[args.buf].filetype] then
			vim.b[args.buf].snacks_indent = false
		end
	end,
})

local function toast_style(buf, notif, ctx)
	ctx.opts.border = "rounded"
	ctx.opts.title = nil

	local lines = vim.split(notif.msg or "", "\n", { plain = true })
	local icon = vim.trim(notif.icon or "")
	local title = notif.title
	if title == "Notify" or title == "Notification" then
		title = nil
	end

	local prefix = icon ~= "" and (icon .. "  ") or ""
	local title_part = (title and title ~= "") and (title .. " · ") or ""
	lines[1] = prefix .. title_part .. (lines[1] or "")
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)

	if icon ~= "" then
		vim.api.nvim_buf_set_extmark(buf, ctx.ns, 0, 0, {
			end_col = #icon,
			hl_group = ctx.hl.icon,
		})
	end
	if title_part ~= "" then
		vim.api.nvim_buf_set_extmark(buf, ctx.ns, 0, #prefix, {
			end_col = #prefix + #title,
			hl_group = ctx.hl.title,
		})
	end
end

return {
	"folke/snacks.nvim",
	priority = 1000,
	lazy = false,
	opts = {
		bufdelete = { enabled = true },
		picker = { enabled = true },
		styles = {
			notification = {
				wo = {
					winblend = 0,
					wrap = true,
				},
			},
		},
		notifier = {
			enabled = true,
			style = toast_style,
			timeout = 2400,
			width = { min = 18, max = 0.38 },
			margin = { top = 1, right = 1, bottom = 1 },
			gap = 1,
			padding = true,
			icons = {
				error = "",
				warn = "",
				info = "",
				debug = "",
				trace = "󰌵",
			},
		},
		indent = {
			enabled = true,
			priority = 1,
			char = "▏",
			only_scope = false,
			only_current = false,
			hl = "SnacksIndent",
			animate = { enabled = false },
			scope = {
				enabled = true,
				priority = 200,
				char = "▏",
				underline = false,
				only_current = false,
				hl = "SnacksIndentScope",
			},
		},
		scroll = { enabled = false },
		dashboard = {
			enabled = true,
			preset = {
				header = [[
   NEOVIM 

  Think Different.
]],
				keys = {
					{ icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
					{ icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
					{ icon = " ", key = "g", desc = "Find Text", action = ":lua Snacks.dashboard.pick('live_grep')" },
					{ icon = " ", key = "r", desc = "Recent Files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
					{ icon = " ", key = "c", desc = "Config", action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})" },
					{ icon = " ", key = "s", desc = "Restore Session", section = "session" },
					{ icon = " ", key = "q", desc = "Quit", action = ":qa" },
				},
			},
		},
	},
	keys = {
		{ "<leader><CR>", function() Snacks.notifier.show_history() end, desc = "Notification history" },
		{ "<leader>ff", function() Snacks.picker.files() end, desc = "Find files" },
		{ "<leader>fl", function() Snacks.picker.grep() end, desc = "Live grep" },
		{ "<leader>fm", function() Snacks.picker.marks() end, desc = "Marks" },
		{ "<leader>fr", function() Snacks.picker.registers() end, desc = "Registers" },
		{ "<leader>fb", function() Snacks.picker.buffers() end, desc = "Buffers" },
		{ "<leader>fh", function() Snacks.picker.lines() end, desc = "Buffer lines" },
		{ "<leader>gb", function() Snacks.picker.git_branches() end, desc = "Git branches" },
		{ "<leader>gc", function() Snacks.picker.git_log() end, desc = "Git commits" },
		{ "<leader>gs", function() Snacks.picker.git_status() end, desc = "Git status" },
	},
}
