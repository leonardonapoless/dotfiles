-- Enable LuaJIT bytecode cache for faster module loading
if vim.loader then
	vim.loader.enable()
end

-- Core config (sets mapleader before lazy.nvim)
require("buffer_settings")
require("remap_tools")
require("remaps")

-- Plugin manager
require("lazy_bootstrap")
require("lazy").setup({
	-- Core
	require("plugin._snacks"),
	require("colorscheme.gruvbox"),

	-- Navigation
	require("plugin.mini_surround"),
	require("plugin._flash"),
	require("plugin.oil"),
	require("plugin.neo_tree"),
	require("plugin.harpoon2"),

	-- Editing & Syntax
	require("plugin.undotree"),
	require("plugin.treesitter_textobjects"),
	require("ui.treesitter"),

	-- LSP & Tooling
	require("lsp.lsp_config"),
	require("lsp.blink_cmp"),
	require("lsp._lazydev"),
	require("plugin.conform"),
	require("plugin.lint"),
	require("plugin.trouble"),
	require("plugin.java"),

	-- Git
	require("plugin.diffview"),
	require("plugin._neogit"),
	require("ui._gitsigns"),
	require("plugin.octo"),

	-- UI
	require("plugin.whichkey"),
	require("ui._tabby"),
	require("ui.nvim_web_devicons"),
	require("ui.rainbow_delimiters"),
	require("plugin.noice"),
	require("plugin.lualine"),
	require("ui.render_markdown"),
	require("ui._treesitter_context"),
	require("ui.smear_cursor"),

	-- Debug & Languages
	require("plugin.dap"),
	require("plugin.react"),
	require("plugin.juce"),
	require("plugin.runner"),
}, {
	ui = { border = "rounded" },
	change_detection = { notify = false },
	checker = { enabled = false },
	performance = {
		cache = { enabled = true },
		rtp = {
			disabled_plugins = {
				"gzip",
				"matchit",
				"netrwPlugin",
				"tarPlugin",
				"tohtml",
				"tutor",
				"zipPlugin",
			},
		},
	},
})

require("checks")

-- Apply saved theme (gruvbox-material or noir; <leader>tt to toggle)
require("colorscheme").apply_saved_theme()
