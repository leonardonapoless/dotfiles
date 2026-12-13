return {
	"lewis6991/gitsigns.nvim",
	event = { "BufReadPre", "BufNewFile" },
	opts = {
		signs = {
			add = { text = "▎" },
			change = { text = "▎" },
			delete = { text = "" },
			topdelete = { text = "‾" },
			changedelete = { text = "~" },
			untracked = { text = "▎" },
		},
		on_attach = function(bufnr)
			local gs = require("gitsigns")
			local function map(mode, l, r, desc)
				vim.keymap.set(mode, l, r, { buffer = bufnr, desc = "Git: " .. desc })
			end

			map("n", "]c", function()
				if vim.wo.diff then
					vim.cmd.normal({ "]c", bang = true })
				else
					gs.nav_hunk("next")
				end
			end, "Next hunk")

			map("n", "[c", function()
				if vim.wo.diff then
					vim.cmd.normal({ "[c", bang = true })
				else
					gs.nav_hunk("prev")
				end
			end, "Previous hunk")

			map("n", "<leader>ghs", gs.stage_hunk, "Stage hunk")
			map("n", "<leader>ghr", gs.reset_hunk, "Reset hunk")
			map("n", "<leader>ghu", gs.undo_stage_hunk, "Undo stage hunk")
			map("v", "<leader>ghs", function() gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Stage hunk")
			map("v", "<leader>ghr", function() gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Reset hunk")
			map("n", "<leader>ghp", gs.preview_hunk_inline, "Preview hunk inline")

			map("n", "<leader>gsb", gs.stage_buffer, "Stage buffer")
			map("n", "<leader>grb", gs.reset_buffer, "Reset buffer")

			map("n", "<leader>gB", function() gs.blame_line({ full = true }) end, "Blame line")
			map("n", "<leader>gt", gs.toggle_current_line_blame, "Toggle inline blame")

			map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", "Select hunk")
		end,
	},
}
