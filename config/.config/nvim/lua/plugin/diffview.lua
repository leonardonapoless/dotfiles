return {
	"sindrets/diffview.nvim",
	config = function()
		vim.api.nvim_create_user_command("Diff", "DiffviewOpen", { desc = "Open Diffview" })
	end,
	keys = {
		{ "<leader>gd", "<cmd>DiffviewOpen<cr>", mode = "n", desc = "Diffview: Open Diff" },
		{ "<leader>gH", "<cmd>DiffviewFileHistory<cr>", mode = "n", desc = "Diffview: File History" },
	},
	cmd = {
		"DiffviewOpen",
		"DiffviewFileHistory",
		"DiffviewClose",
		"DiffviewToggleFiles",
		"DiffviewFocusFiles",
		"DiffviewRefresh",
		"Diff",
	},
}
