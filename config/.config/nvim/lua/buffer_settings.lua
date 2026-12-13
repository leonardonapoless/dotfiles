-- Leader keys (must load before lazy.nvim)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- UI & Chrome
vim.opt.termguicolors = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes"
vim.opt.cursorline = true
vim.opt.showmode = false
vim.opt.cmdheight = 0
vim.opt.laststatus = 3
vim.opt.showtabline = 1
vim.opt.winborder = "rounded"
vim.opt.fillchars = { eob = " ", fold = " ", diff = "╱" }
vim.opt.shortmess:append("sI")

-- Indentation
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.smartindent = true

-- Text display & Folding
vim.opt.linebreak = true
vim.opt.breakindent = true
vim.opt.wrap = false
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevelstart = 99

-- Scrolling & Performance
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8
vim.opt.updatetime = 200
vim.opt.timeoutlen = 300
vim.opt.synmaxcol = 300
vim.opt.redrawtime = 1500

-- Persistent undo & Confirmation
vim.opt.undofile = true
vim.opt.undolevels = 10000
vim.opt.confirm = true

-- Search
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = true
vim.opt.incsearch = true

-- Splits
vim.opt.splitbelow = true
vim.opt.splitright = true

-- Clipboard (macOS pbcopy/pbpaste)
vim.opt.clipboard = "unnamedplus"

-- Completion
vim.opt.completeopt = "menu,menuone,noselect"
vim.opt.pumheight = 10

-- File handling
vim.opt.backup = false
vim.opt.swapfile = false
vim.opt.fileencoding = "utf-8"

-- Disable unused remote providers & legacy built-in plugins
local disabled_providers = { "python3", "ruby", "perl", "node" }
for _, p in ipairs(disabled_providers) do
	vim.g["loaded_" .. p .. "_provider"] = 0
end

local disabled_built_ins = {
	"getscript", "getscriptPlugin", "vimball", "vimballPlugin",
	"logipat", "rrhelper", "spellfile_plugin",
}
for _, plugin in ipairs(disabled_built_ins) do
	vim.g["loaded_" .. plugin] = 1
end

-- Subtle highlight on yank
vim.api.nvim_create_autocmd("TextYankPost", {
	group = vim.api.nvim_create_augroup("user_yank_highlight", { clear = true }),
	callback = function()
		vim.hl.on_yank({ timeout = 150 })
	end,
})
