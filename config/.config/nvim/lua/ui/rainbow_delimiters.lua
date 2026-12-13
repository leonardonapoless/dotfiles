return {
	"HiPhish/rainbow-delimiters.nvim",
	event = { "BufReadPost", "BufNewFile" },
	config = function()
		local rainbow_delimiters = require("rainbow-delimiters")

		vim.g.rainbow_delimiters = {
			strategy = {
				[""] = rainbow_delimiters.strategy["global"],
				vim = rainbow_delimiters.strategy["local"],
			},
			query = {
				[""] = "rainbow-delimiters",
				lua = "rainbow-blocks",
			},
			blacklist = {
				"oil", "noice", "msg", "prompt", "terminal", "quickfix",
				"toggleterm", "snacks_dashboard", "snacks_notif", "neo-tree",
				"help", "lazy", "mason", "notify", "trouble", "DressingInput",
				"neogit",
			},
			condition = function(bufnr)
				local filetype = vim.bo[bufnr].filetype
				if not filetype or filetype == "" or filetype:match("^snacks_") then
					return false
				end
				local ok, parser = pcall(vim.treesitter.get_parser, bufnr)
				return ok and parser ~= nil
			end,
		}
	end,
}
