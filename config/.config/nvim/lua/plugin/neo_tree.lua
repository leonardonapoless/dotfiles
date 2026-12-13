return {
	"nvim-neo-tree/neo-tree.nvim",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"MunifTanjim/nui.nvim",
		"nvim-tree/nvim-web-devicons",
	},
	keys = {
		{ "<leader>pv", "<cmd>Neotree toggle<cr>", mode = "n", desc = "Toggle Neo-tree" },
	},
	cmd = "Neotree",
	opts = {
		close_if_last_window = true,
		popup_border_style = "rounded",
		event_handlers = {
			{
				event = "neo_tree_buffer_enter",
				handler = function()
					vim.opt_local.relativenumber = true
				end,
			},
		},
		window = {
			position = "left",
			width = 34,
			mapping_options = {
				noremap = true,
				nowait = true,
			},
			mappings = {
				["<space>"] = { "toggle_node", nowait = false },
				["<2-LeftMouse>"] = "open",
				["<cr>"] = "open",
				["<esc>"] = "cancel",
				["P"] = { "toggle_preview", config = { use_float = true } },
				["l"] = "focus_preview",
				["s"] = function() require("flash").jump() end,
				["S"] = function() require("flash").treesitter() end,
				["t"] = "open_tabnew",
				["C"] = "close_node",
				["z"] = "close_all_nodes",
				["a"] = { "add", config = { show_path = "none" } },
				["A"] = "add_directory",
				["d"] = "delete",
				["r"] = "rename",
				["b"] = "rename_basename",
				["y"] = "copy_to_clipboard",
				["x"] = "cut_to_clipboard",
				["p"] = "paste_from_clipboard",
				["c"] = "copy",
				["m"] = "move",
				["q"] = "close_window",
				["R"] = "refresh",
				["?"] = "show_help",
				["<"] = "prev_source",
				[">"] = "next_source",
				["i"] = "show_file_details",
			},
		},
	},
}
