return {
	"folke/which-key.nvim",
	event = "VeryLazy",
	opts = {
		preset = "helix",
		delay = 300,
		win = {
			border = "rounded",
			padding = { 1, 2 },
		},
		plugins = {
			marks = true,
			registers = true,
			spelling = { enabled = true, suggestions = 20 },
			presets = {
				operators = true,
				motions = true,
				text_objects = true,
				windows = true,
				nav = true,
				z = true,
				g = true,
			},
		},
		icons = {
			breadcrumb = "»",
			separator = "➜",
			group = "+",
		},
	},
	config = function(_, opts)
		local wk = require("which-key")
		wk.setup(opts)
		wk.add({
			{ "<leader>a", group = "Register A" },
			{ "<leader>b", group = "Buffer" },
			{ "<leader>c", group = "Code/Comments" },
			{ "<leader>d", group = "Debug" },
			{ "<leader>f", group = "Find/Files" },
			{ "<leader>g", group = "Git" },
			{ "<leader>h", group = "Harpoon/Here" },
			{ "<leader>j", group = "Java" },
			{ "<leader>J", group = "JUCE/C++" },
			{ "<leader>l", group = "LSP/Diagnostics" },
			{ "<leader>r", group = "Run/Execute" },
			{ "<leader>s", group = "Spell/Search" },
			{ "<leader>t", group = "Tab/Terminal/Theme" },
			{ "<leader>u", group = "UI/Toggle" },
			{ "<leader>w", group = "Write/Workspace" },
			{ "<leader>y", group = "Yank" },
			{ "g", group = "Go to..." },
			{ "gs", group = "Surround" },
			{ "[", group = "Previous..." },
			{ "]", group = "Next..." },
			{ "z", group = "Fold/Scroll/Spell" },
		})
	end,
}
