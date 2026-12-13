return {
	"sphamba/smear-cursor.nvim",
	event = "VeryLazy",
	keys = {
		{
			"<leader>uc",
			function()
				require("smear_cursor").toggle()
			end,
			desc = "Toggle smear cursor",
		},
	},
	config = function()
		local smear = require("smear_cursor")
		local smear_color = require("smear_cursor.color")

		local function theme_colors()
			if vim.g.colors_name == "noir" then
				return "#ffffff", "#000000"
			end
			return "#ebdbb2", "#282828"
		end

		local cursor_color, fallback_bg = theme_colors()

		smear.setup({
			cursor_color = cursor_color,
			transparent_bg_fallback_color = fallback_bg,

			-- Frame-rate-independent smooth glide (speed stays identical across 60Hz/120Hz displays)
			time_interval = 11,
			stiffness = 0.35,
			trailing_stiffness = 0.22,
			trailing_exponent = 1.8,
			anticipation = 0.0,
			damping = 0.78,
			distance_stop_animating = 0.05,

			-- Insert mode feel
			smear_insert_mode = true,
			stiffness_insert_mode = 0.35,
			trailing_stiffness_insert_mode = 0.28,
			damping_insert_mode = 0.82,

			-- Silky gradient & landing
			color_levels = 32,
			gamma = 1.8,
			gradient_exponent = 1.5,
			volume_reduction_exponent = 0.25,
			minimum_volume_factor = 0.75,
			never_draw_over_target = false,
			hide_target_hack = false,

			-- Navigation & jumps
			smear_between_buffers = true,
			smear_between_neighbor_lines = true,
			scroll_buffer_space = true,
			min_horizontal_distance_smear = 0,
			min_vertical_distance_smear = 0,
			max_length = 28,
			smear_to_cmd = false,

			legacy_computing_symbols_support = false,
			filetypes_disabled = { "snacks_dashboard", "neo-tree" },
		})

		vim.api.nvim_create_autocmd("ColorScheme", {
			group = vim.api.nvim_create_augroup("user_smear_cursor_theme", { clear = true }),
			callback = function()
				local cc, bg = theme_colors()
				smear.cursor_color = cc
				smear.transparent_bg_fallback_color = bg
				smear_color.clear_cache()
			end,
		})
	end,
}
