return {
	"nanozuki/tabby.nvim",
	event = "VeryLazy",
	keys = {
		{ "<leader>tar", ":Tabby rename_tab ", desc = "Rename tab" },
	},
	config = function()
		require("tabby.tabline").set(function(line)
			return {
				line.tabs().foreach(function(tab)
					local hl = tab.is_current() and "TabLineSel" or "TabLine"
					local name = tab.name()
					if not name or name == "" then
						name = "[No Name]"
					end
					return {
						line.sep(" ", hl, "TabLineFill"),
						string.format("%d · %s", tab.number(), name),
						line.sep(" ", hl, "TabLineFill"),
						hl = hl,
					}
				end),
				line.spacer(),
				hl = "TabLineFill",
			}
		end)
	end,
}
