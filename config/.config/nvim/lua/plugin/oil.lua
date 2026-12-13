return {
	"stevearc/oil.nvim",
	cmd = "Oil",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	keys = {
		{ "-", "<cmd>Oil<cr>", desc = "Oil: Parent directory" },
		{ "<leader>vp", "<cmd>Oil<cr>", desc = "Oil: Open directory" },
	},
	init = function()
		if vim.fn.argc(-1) == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
			require("oil")
		end
	end,
	config = function()
		local function pwc()
			local dir = require("remap_tools").current_dir()
			vim.fn.setreg("+", dir)
			vim.notify("Copied folder: " .. dir, vim.log.levels.INFO)
		end

		local function pg()
			local path = vim.fn.getreg("+"):gsub("[%s\r\n]+$", "")
			if path ~= "" then
				require("oil").open(path)
			end
		end

		local function pick_folder_for_oil(dirs_only)
			local opts = {
				title = dirs_only and "Go to folder" or "Go to file folder",
				hidden = true,
				confirm = function(picker, item)
					picker:close()
					if not item then
						return
					end
					local path = item._path or (item.cwd and vim.fs.joinpath(item.cwd, item.file)) or item.file
					if not path then
						return
					end
					local target = dirs_only and path or vim.fn.fnamemodify(path, ":h")
					require("oil").open(target)
				end,
			}
			if dirs_only then
				opts.args = { "--type", "d" }
			end
			Snacks.picker.files(opts)
		end

		local full_view = false
		local function toggle_full_view()
			full_view = not full_view
			require("oil").set_columns(full_view and { "icon", "permissions", "size", "mtime" } or { "icon" })
		end

		require("oil").setup({
			default_file_explorer = true,
			columns = { "icon" },
			watch_for_changes = true,
			view_options = {
				show_hidden = true,
				natural_order = true,
			},
			float = { border = "rounded" },
			preview = { border = "rounded", update_on_cursor_moved = true },
			progress = { border = "rounded" },
			ssh = { border = "rounded" },
			keymaps_help = { border = "rounded" },
			keymaps = {
				["<leader>pg"] = { pg, desc = "Open Oil from clipboard" },
				["<leader>pwc"] = { pwc, desc = "Copy current folder path" },
				["<leader>="] = { function() pick_folder_for_oil(true) end, desc = "Go to folder" },
				["<leader>-"] = { function() pick_folder_for_oil(false) end, desc = "Go to file folder" },
				["<C-s>"] = { toggle_full_view, desc = "Toggle detailed columns" },
				["<C-CR>"] = "actions.open_external",
				["~"] = false,
				["`"] = false,
			},
		})
	end,
}
