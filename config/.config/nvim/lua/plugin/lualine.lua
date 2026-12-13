return {
	"nvim-lualine/lualine.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	event = "VeryLazy",
	config = function()
		local function build_theme()
			local is_noir = vim.g.colors_name == "noir"
			local p = is_noir
					and {
						normal = "#ffffff",
						insert = "#d4d4d4",
						visual = "#b0b0b0",
						replace = "#ff5555",
						command = "#d4d4d4",
						primary = "#e6e6e6",
						muted = "#666666",
					}
				or {
					normal = "#d4be98",
					insert = "#a9b665",
					visual = "#d8a657",
					replace = "#ea6962",
					command = "#7daea3",
					primary = "#ebdbb2",
					muted = "#7c6f64",
				}

			local function mode_style(accent)
				return {
					a = { fg = accent, bg = "NONE", gui = "bold" },
					b = { fg = p.primary, bg = "NONE" },
					c = { fg = p.muted, bg = "NONE" },
					x = { fg = p.muted, bg = "NONE" },
					y = { fg = p.muted, bg = "NONE" },
					z = { fg = p.muted, bg = "NONE" },
				}
			end

			return {
				normal = mode_style(p.normal),
				insert = mode_style(p.insert),
				visual = mode_style(p.visual),
				replace = mode_style(p.replace),
				command = mode_style(p.command),
				inactive = mode_style(p.muted),
			}
		end

		local function diff_source()
			local gs = vim.b.gitsigns_status_dict
			if gs then
				return { added = gs.added, modified = gs.changed, removed = gs.removed }
			end
		end

		local function lsp_summary()
			local clients = vim.lsp.get_clients({ bufnr = 0 })
			if #clients == 0 then
				return ""
			end
			if #clients == 1 then
				return clients[1].name
			end
			return clients[1].name .. " +" .. (#clients - 1)
		end

		local function macro_recording()
			local reg = vim.fn.reg_recording()
			return reg ~= "" and ("󰑋 @" .. reg) or ""
		end

		local function cwd_path_relative()
			local path
			if vim.bo.filetype == "oil" then
				local ok, oil = pcall(require, "oil")
				if ok then
					local dir = oil.get_current_dir()
					if dir then
						path = vim.fn.fnamemodify(dir, ":~")
					end
				end
			end
			if not path or path == "" then
				path = vim.fn.expand("%:~:.")
			end
			if path == "" then
				path = "[No Name]"
			end
			local flags = {}
			if vim.bo.modified then
				table.insert(flags, "+")
			end
			if vim.bo.readonly then
				table.insert(flags, "󰌾")
			end
			return #flags > 0 and (path .. " " .. table.concat(flags, " ")) or path
		end

		local function setup_lualine()
			require("lualine").setup({
				options = {
					theme = build_theme(),
					component_separators = "",
					section_separators = "",
					globalstatus = true,
					disabled_filetypes = {
						statusline = { "dashboard", "alpha", "snacks_dashboard" },
					},
				},
				sections = {
					lualine_a = {
						{
							"mode",
							fmt = function(str)
								return str:lower()
							end,
						},
					},
					lualine_b = {
						{ cwd_path_relative },
					},
					lualine_c = {
						{ "branch", icon = "" },
						{
							"diff",
							source = diff_source,
							symbols = { added = "+", modified = "~", removed = "-" },
							colored = true,
						},
						{ macro_recording, color = "DiagnosticWarn" },
					},
					lualine_x = {
						{
							"diagnostics",
							sources = { "nvim_diagnostic" },
							symbols = { error = " ", warn = " ", info = " ", hint = "󰌵 " },
						},
						{ lsp_summary },
						{
							"encoding",
							cond = function()
								return vim.bo.fileencoding ~= "" and vim.bo.fileencoding ~= "utf-8"
							end,
						},
						{
							"fileformat",
							cond = function()
								return vim.bo.fileformat ~= "unix"
							end,
						},
					},
					lualine_y = {
						{ "filetype", icon_only = true, padding = { left = 1, right = 0 } },
					},
					lualine_z = {
						{
							function()
								return "%l:%c  %P"
							end,
						},
					},
				},
				inactive_sections = {
					lualine_a = {},
					lualine_b = {},
					lualine_c = { { "filename", path = 1 } },
					lualine_x = { "location" },
					lualine_y = {},
					lualine_z = {},
				},
				extensions = { "neo-tree", "fugitive", "trouble", "lazy", "oil" },
			})
		end

		setup_lualine()
		vim.api.nvim_create_autocmd("ColorScheme", {
			group = vim.api.nvim_create_augroup("user_lualine_theme", { clear = true }),
			callback = setup_lualine,
		})
	end,
}
