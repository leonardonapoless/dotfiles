return {
	"NeogitOrg/neogit",
	cmd = { "Neogit", "Neog", "Ng" },
	keys = {
		{
			"<leader>gg",
			function()
				local cwd = require("remap_tools").current_dir()
				require("neogit").open({ cwd = cwd })
			end,
			desc = "Neogit: Open Status",
		},
	},
	dependencies = {
		"nvim-lua/plenary.nvim",
		"sindrets/diffview.nvim",
		"folke/snacks.nvim",
	},
	config = function()
		vim.api.nvim_create_user_command("Neog", "Neogit", { desc = "Open Neogit" })
		require("neogit").setup({
			disable_relative_line_numbers = false,
			disable_line_numbers = false,
			integrations = {
				diffview = true,
				snacks = true,
			},
			commit_editor = { kind = "floating" },
			commit_select_view = { kind = "tab" },
			commit_view = {
				kind = "vsplit",
				verify_commit = vim.fn.executable("gpg") == 1,
			},
			log_view = { kind = "tab" },
			rebase_editor = { kind = "auto" },
			reflog_view = { kind = "tab" },
			merge_editor = { kind = "auto" },
			preview_buffer = { kind = "floating_console" },
			popup = { kind = "split" },
			stash = { kind = "tab" },
			refs_view = { kind = "tab" },
			mappings = {
				popup = {
					["?"] = false,
					["g?"] = "HelpPopup",
				},
				status = {
					["1"] = false,
					["2"] = false,
					["3"] = false,
					["4"] = false,
					["<c-1>"] = "Depth1",
					["<c-2>"] = "Depth2",
					["<c-3>"] = "Depth3",
					["<c-4>"] = "Depth4",
				},
			},
		})
	end,
}
