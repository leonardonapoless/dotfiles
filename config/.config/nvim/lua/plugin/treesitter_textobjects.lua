return {
	"nvim-treesitter/nvim-treesitter-textobjects",
	event = { "BufReadPost", "BufNewFile" },
	dependencies = { "nvim-treesitter/nvim-treesitter" },
	config = function()
		local ok, configs = pcall(require, "nvim-treesitter.configs")
		if not ok then
			return
		end
		configs.setup({
			textobjects = {
				select = {
					enable = true,
					lookahead = true,
					keymaps = {
						["ap"] = "@parameter.outer",
						["ip"] = "@parameter.inner",
						["ii"] = "@conditional.inner",
						["ai"] = "@conditional.outer",
						["as"] = "@block.outer",
						["is"] = "@block.inner",
						["af"] = "@function.outer",
						["if"] = "@function.inner",
						["ac"] = "@class.outer",
						["ic"] = { query = "@class.inner", desc = "Select inner part of a class region" },
						["az"] = { query = "@fold", query_group = "folds" },
						["a="] = { query = "@assignment.outer" },
						["i="] = { query = "@assignment.inner" },
						["l="] = { query = "@assignment.lhs" },
						["r="] = { query = "@assignment.rhs" },
					},
					selection_modes = {
						["@parameter.outer"] = "v",
						["@function.outer"] = "V",
						["@class.outer"] = "<c-v>",
					},
					include_surrounding_whitespace = false,
				},
				move = {
					enable = true,
					set_jumps = true,
					goto_next_start = {
						["]z"] = { query = "@fold", query_group = "folds" },
						["]s"] = { query = "@block.outer" },
						["]f"] = "@function.outer",
						["]i"] = "@conditional",
					},
					goto_previous_start = {
						["[z"] = { query = "@fold", query_group = "folds" },
						["[s"] = { query = "@block.outer" },
						["[f"] = "@function.outer",
						["[i"] = "@conditional",
					},
				},
			},
		})
	end,
}
