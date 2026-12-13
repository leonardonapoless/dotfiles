return {
	"folke/noice.nvim",
	event = "VeryLazy",
	dependencies = {
		"MunifTanjim/nui.nvim",
		"folke/snacks.nvim",
	},
	opts = {
		lsp = {
			progress = {
				enabled = true,
				view = "mini",
			},
			override = {
				["vim.lsp.util.convert_input_to_markdown_lines"] = true,
				["vim.lsp.util.stylize_markdown"] = true,
			},
		},
		presets = {
			bottom_search = true,
			command_palette = false,
			long_message_to_split = true,
			inc_rename = false,
			lsp_doc_border = true,
		},
		views = {
			cmdline = {
				position = { row = "100%", col = 0 },
				size = { width = "100%", height = "auto" },
				border = { style = "none", padding = { 0, 1 } },
				win_options = {
					winblend = 0,
					winhighlight = {
						Normal = "NoiceCmdline",
						IncSearch = "",
						CurSearch = "",
						Search = "",
					},
				},
			},
			cmdline_popupmenu = {
				border = { style = "rounded", padding = { 0, 1 } },
				win_options = {
					winblend = 0,
					winhighlight = {
						Normal = "NormalFloat",
						FloatBorder = "FloatBorder",
					},
				},
			},
			mini = {
				position = { row = -2, col = "100%" },
				win_options = { winblend = 0 },
			},
		},
		cmdline = {
			enabled = true,
			view = "cmdline",
			format = {
				cmdline = { pattern = "^:", icon = "", lang = "vim", title = "" },
				search_down = { kind = "search", pattern = "^/", icon = "", lang = "regex", title = "" },
				search_up = { kind = "search", pattern = "^%?", icon = "", lang = "regex", title = "" },
				filter = { pattern = "^:%s*!", icon = "$", lang = "bash", title = "" },
				lua = { pattern = { "^:%s*lua%s+", "^:%s*lua%s*=%s*", "^:%s*=%s*" }, icon = "", lang = "lua", title = "" },
				help = { pattern = "^:%s*he?l?p?%s+", icon = "󰋖", title = "" },
			},
		},
		messages = {
			enabled = true,
			view = "mini",
			view_error = "notify",
			view_warn = "notify",
			view_history = "messages",
			view_search = "virtualtext",
		},
		routes = {
			{
				filter = {
					event = "msg_show",
					any = {
						{ find = "%d+L, %d+B" },
						{ find = "; after #%d+" },
						{ find = "; before #%d+" },
						{ find = "%d+ fewer lines" },
						{ find = "%d+ more lines" },
						{ find = "lines yanked" },
					},
				},
				opts = { skip = true },
			},
		},
	},
}
