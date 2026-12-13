return {
	"ThePrimeagen/harpoon",
	branch = "harpoon2",
	dependencies = { "nvim-lua/plenary.nvim" },
	keys = function()
		local keys = {
			{ "<leader>ha", function() require("harpoon"):list():add() end, desc = "Harpoon: Add file" },
			{
				"<leader>hs",
				function()
					local harpoon = require("harpoon")
					harpoon.ui:toggle_quick_menu(harpoon:list())
				end,
				desc = "Harpoon: Toggle menu",
			},
			{ "<leader>hn", function() require("harpoon"):list():next() end, desc = "Harpoon: Next file" },
			{ "<leader>hp", function() require("harpoon"):list():prev() end, desc = "Harpoon: Previous file" },
		}
		for i = 1, 9 do
			table.insert(keys, {
				"<C-" .. i .. ">",
				function() require("harpoon"):list():select(i) end,
				desc = "Harpoon file " .. i,
			})
		end
		for i = 1, 5 do
			table.insert(keys, {
				"<M-" .. i .. ">",
				function() require("harpoon"):list():select(i) end,
				desc = "Harpoon file " .. i,
			})
		end
		return keys
	end,
	config = function()
		require("harpoon"):setup()
	end,
}
