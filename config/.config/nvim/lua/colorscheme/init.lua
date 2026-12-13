-- Theme Switcher: toggle between noir (B&W) and gruvbox-material
-- Persists choice to ~/.cache/nvim/theme_choice

local M = {}

M.themes = { "noir", "gruvbox-material" }
M.cache_file = vim.fn.stdpath("cache") .. "/theme_choice"

local function write_osc(seq)
	if #vim.api.nvim_list_uis() > 0 and vim.fn.has("gui_running") == 0 then
		io.stdout:write(seq)
		io.stdout:flush()
	end
end

local function sync_terminal_bg(name)
	if name == "noir" and vim.g.noir_opaque then
		write_osc("\027]11;#000000\007")
	else
		write_osc("\027]111\007")
	end
end

function M._sync_warp_file(settings_path, name)
	local ok, lines = pcall(vim.fn.readfile, settings_path)
	if not ok or type(lines) ~= "table" then
		return false
	end

	local noir_theme = string.format(
		'theme = { custom = { name = "Noir", path = "%s/.warp/themes/noir.yaml" } }',
		vim.env.HOME
	)
	local target_line = name == "noir" and noir_theme or 'theme = "gruvbox_dark"'

	local in_themes = false
	local changed = false
	for i, line in ipairs(lines) do
		if line:match("^%[appearance%.themes%]%s*$") then
			in_themes = true
		elseif in_themes and line:match("^%[") then
			break
		elseif in_themes and line:match("^theme%s*=") then
			if line ~= target_line then
				lines[i] = target_line
				changed = true
			end
			break
		end
	end

	if changed then
		vim.fn.writefile(lines, settings_path)
	end
	return changed
end

local function sync_warp_theme(name)
	if #vim.api.nvim_list_uis() == 0 or vim.env.TERM_PROGRAM ~= "WarpTerminal" then
		return
	end
	M._sync_warp_file(vim.env.HOME .. "/.warp/settings.toml", name)
end

vim.api.nvim_create_autocmd("VimLeavePre", {
	group = vim.api.nvim_create_augroup("user_osc11_reset", { clear = true }),
	callback = function()
		write_osc("\027]111\007")
	end,
})

function M.get_saved_theme()
	local ok, content = pcall(vim.fn.readfile, M.cache_file)
	if ok and content[1] and vim.tbl_contains(M.themes, content[1]) then
		return content[1]
	end
	return "gruvbox-material"
end

function M.save_theme(name)
	vim.fn.mkdir(vim.fn.stdpath("cache"), "p")
	vim.fn.writefile({ name }, M.cache_file)
end

local function configure_gruvbox()
	vim.g.gruvbox_material_background = "hard"
	vim.g.gruvbox_material_better_performance = 1
	vim.g.gruvbox_material_transparent_background = 1
	vim.g.gruvbox_material_foreground = "material"
	vim.g.gruvbox_material_enable_italic = 1
end

local function gruvbox_overrides()
	local hl = function(group, opts)
		vim.api.nvim_set_hl(0, group, opts)
	end
	hl("String", { fg = "#ebdbb2" })
	hl("Function", { fg = "#ebdbb2" })
	hl("@function.call", { link = "Function" })
	hl("@method.call", { link = "Function" })
	hl("OilDir", { fg = "#ebdbb2", bold = true })
	hl("StatusLine", { bg = "NONE" })
	hl("StatusLineNC", { bg = "NONE" })
	hl("MsgArea", { bg = "NONE" })
	hl("NormalFloat", { fg = "#ebdbb2", bg = "NONE" })
	hl("FloatBorder", { fg = "#504945", bg = "NONE" })
	hl("FloatTitle", { fg = "#d4be98", bg = "NONE", bold = true })
	hl("WinSeparator", { fg = "#3c3836" })
	hl("SnacksIndent", { fg = "#2c2a28" })
	hl("SnacksIndentScope", { fg = "#7c6f64" })
	hl("NoiceCmdline", { fg = "#ebdbb2", bg = "NONE" })
	hl("NoiceCmdlineIcon", { fg = "#d4be98", bg = "NONE" })
	hl("NoiceCmdlineIconSearch", { fg = "#d8a657", bg = "NONE" })
	hl("NoiceCmdlinePopup", { fg = "#ebdbb2", bg = "NONE" })
	hl("NoiceCmdlinePopupBorder", { fg = "#504945", bg = "NONE" })
	hl("NoiceMini", { fg = "#a89984", bg = "NONE" })
	hl("BlinkCmpMenu", { fg = "#ebdbb2", bg = "NONE" })
	hl("BlinkCmpMenuBorder", { fg = "#504945", bg = "NONE" })
	hl("BlinkCmpDoc", { fg = "#ebdbb2", bg = "NONE" })
	hl("BlinkCmpDocBorder", { fg = "#504945", bg = "NONE" })
	hl("SnacksNotifierInfo", { fg = "#ebdbb2", bg = "NONE" })
	hl("SnacksNotifierWarn", { fg = "#d8a657", bg = "NONE" })
	hl("SnacksNotifierError", { fg = "#ea6962", bg = "NONE" })
	hl("SnacksNotifierBorderInfo", { fg = "#504945", bg = "NONE" })
	hl("SnacksNotifierBorderWarn", { fg = "#5c4d2e", bg = "NONE" })
	hl("SnacksNotifierBorderError", { fg = "#5c302e", bg = "NONE" })
	hl("SnacksNotifierMinimal", { fg = "#ebdbb2", bg = "NONE" })
end

function M.apply_theme(name, save)
	if name == "gruvbox-material" then
		configure_gruvbox()
		vim.cmd("colorscheme gruvbox-material")
		gruvbox_overrides()
	else
		require("colorscheme.noir").setup()
	end
	sync_terminal_bg(name)
	if save ~= false then
		sync_warp_theme(name)
		M.save_theme(name)
	end
end

function M.apply_saved_theme()
	M.apply_theme(M.get_saved_theme(), false)
end

function M.toggle()
	local current = M.get_saved_theme()
	local idx = 1
	for i, t in ipairs(M.themes) do
		if t == current then
			idx = i
			break
		end
	end
	local next_theme = M.themes[(idx % #M.themes) + 1]
	M.apply_theme(next_theme)
	vim.notify("Theme: " .. next_theme, vim.log.levels.INFO)
end

function M.toggle_transparency()
	vim.g.noir_opaque = not vim.g.noir_opaque
	if M.get_saved_theme() == "noir" then
		M.apply_theme("noir")
	end
	vim.notify("Noir background: " .. (vim.g.noir_opaque and "pure black" or "transparent"), vim.log.levels.INFO)
end

vim.keymap.set("n", "<leader>tt", M.toggle, { desc = "Toggle Theme (noir ↔ gruvbox)" })
vim.keymap.set("n", "<leader>ub", M.toggle_transparency, { desc = "Toggle noir background (transparent/black)" })

return M
