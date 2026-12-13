return {
	{
		"windwp/nvim-ts-autotag",
		event = "InsertEnter",
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		opts = {
			opts = {
				enable_close = true,
				enable_rename = true,
				enable_close_on_slash = true,
			},
			filetypes = {
				"html", "xml",
				"javascript", "javascriptreact", "typescript", "typescriptreact",
				"svelte", "vue", "tsx", "jsx",
				"markdown", "php", "astro", "glimmer", "handlebars",
			},
		},
	},
	{
		"windwp/nvim-autopairs",
		event = "InsertEnter",
		opts = {
			check_ts = true,
			ts_config = {
				lua = { "string" },
				javascript = { "template_string" },
				javascriptreact = { "template_string", "jsx_element" },
				typescriptreact = { "template_string", "jsx_element" },
			},
			fast_wrap = {
				map = "<M-e>",
				chars = { "{", "[", "(", '"', "'" },
				pattern = [=[[%'%"%>%]%)%}%,]]=],
				end_key = "$",
				keys = "qwertyuiopzxcvbnmasdfghjkl",
				check_comma = true,
				manual_position = true,
				highlight = "Search",
				highlight_grey = "Comment",
			},
		},
	},
	{
		"mattn/emmet-vim",
		ft = {
			"html", "css", "scss", "less",
			"javascript", "javascriptreact", "typescript", "typescriptreact",
			"vue", "svelte", "astro",
		},
		init = function()
			vim.g.user_emmet_mode = "i"
			vim.g.user_emmet_leader_key = "<C-z>"
			vim.g.user_emmet_settings = {
				javascript = { extends = "jsx" },
				javascriptreact = { extends = "jsx" },
				typescript = { extends = "jsx" },
				typescriptreact = { extends = "jsx" },
			}
		end,
	},
}
