return {
	"folke/lazydev.nvim",
	ft = "lua",
	opts = {
		library = {
			{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
		},
		enabled = function()
			return vim.g.lazydev_enabled == nil and true or vim.g.lazydev_enabled
		end,
	},
}
