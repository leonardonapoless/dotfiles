return {
	"nvim-treesitter/nvim-treesitter",
	build = ":TSUpdate",
	event = { "BufReadPost", "BufNewFile" },
	cmd = { "TSUpdate", "TSInstall", "TSUpdateSync" },
	config = function()
		local ok, configs = pcall(require, "nvim-treesitter.configs")
		if not ok then
			return
		end
		configs.setup({
			ensure_installed = {
				"javascript", "html", "css", "python", "go",
				"bash", "json", "typescript", "tsx", "angular",
				-- "swift", -- Requires tree-sitter CLI > 0.26.8 (--no-bindings flag)
				"cpp", "odin", "java", "scss",
				"toml", "yaml", "glsl", "rust", "asm",
			},
			sync_install = false,
			auto_install = true,
			highlight = {
				enable = true,
				additional_vim_regex_highlighting = false,
			},
		})
	end,
}
