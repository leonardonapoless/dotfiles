local servers = {
	"lua_ls",
	"pyright",
	"html",
	"cssls",
	"ts_ls",
	"emmet_ls",
	"angularls",
	"tailwindcss",
	"bashls",
	"clangd",
	"jdtls",
	"glsl_analyzer",
	"asm_lsp",
}

local enabled_servers = {
	"lua_ls",
	"pyright",
	"html",
	"cssls",
	"ts_ls",
	"emmet_ls",
	"angularls",
	"tailwindcss",
	"bashls",
	"clangd",
	"glsl_analyzer",
	"asm_lsp",
}

return {
	{
		"williamboman/mason.nvim",
		cmd = { "Mason", "MasonInstall", "MasonUpdate", "MasonUninstall", "MasonLog" },
		dependencies = { "williamboman/mason-lspconfig.nvim" },
		config = function()
			require("mason").setup({ ui = { border = "rounded" } })
			require("mason-lspconfig").setup({
				ensure_installed = servers,
				automatic_enable = {
					exclude = { "jdtls" }, -- managed by nvim-jdtls in plugin/java.lua
				},
			})
		end,
	},
	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPre", "BufNewFile" },
		cmd = { "LspInfo", "LspStart", "LspStop" },
		init = function()
			-- GLSL filetype detection before BufReadPre/FileType
			vim.filetype.add({
				extension = {
					vert = "glsl",
					frag = "glsl",
					geom = "glsl",
					comp = "glsl",
					tesc = "glsl",
					tese = "glsl",
					glsl = "glsl",
				},
			})
		end,
		config = function()
			local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
			if not vim.env.PATH:find(mason_bin, 1, true) then
				vim.env.PATH = mason_bin .. ":" .. vim.env.PATH
			end

			-- Static blink.cmp capabilities (avoids loading blink.cmp before InsertEnter)
			local capabilities = vim.tbl_deep_extend("force", vim.lsp.protocol.make_client_capabilities(), {
				textDocument = {
					completion = {
						insertTextMode = 1,
						completionItem = {
							snippetSupport = true,
							preselectSupport = false,
							commitCharactersSupport = false,
							insertTextModeSupport = { valueSet = { 1 } },
							resolveSupport = {
								properties = { "documentation", "detail", "additionalTextEdits", "command", "data" },
							},
						},
					},
				},
			})

			local ts_inlay_hints = {
				includeInlayParameterNameHints = "all",
				includeInlayParameterNameHintsWhenArgumentMatchesName = false,
				includeInlayFunctionParameterTypeHints = true,
				includeInlayVariableTypeHints = true,
				includeInlayPropertyDeclarationTypeHints = true,
				includeInlayFunctionLikeReturnTypeHints = true,
				includeInlayEnumMemberValueHints = true,
			}

			vim.lsp.config("*", {
				capabilities = capabilities,
			})

			vim.lsp.config("lua_ls", {
				settings = {
					Lua = {
						workspace = { checkThirdParty = false },
						telemetry = { enable = false },
					},
				},
			})

			vim.lsp.config("clangd", {
				cmd = {
					"clangd",
					"--background-index",
					"--clang-tidy",
					"--header-insertion=iwyu",
					"--completion-style=detailed",
					"--function-arg-placeholders",
					"--fallback-style=llvm",
					"-j=4",
					"--pch-storage=memory",
					"--query-driver=/usr/bin/clang++,/usr/bin/g++,/Applications/Xcode.app/**/clang++",
				},
				init_options = {
					usePlaceholders = true,
					completeUnimported = true,
					clangdFileStatus = true,
					fallbackFlags = {
						"-std=c++17",
						"-I/opt/homebrew/include",
						"-L/opt/homebrew/lib",
						"-DGL_SILENCE_DEPRECATION",
						"-F/System/Library/Frameworks",
					},
				},
			})

			vim.lsp.config("ts_ls", {
				settings = {
					typescript = { inlayHints = ts_inlay_hints },
					javascript = { inlayHints = ts_inlay_hints },
				},
			})

			vim.lsp.config("asm_lsp", {
				filetypes = { "asm", "s", "S" },
				root_markers = { ".git" },
			})

			vim.lsp.enable(enabled_servers)

			if vim.fn.executable("sourcekit-lsp") == 1 then
				vim.lsp.config("sourcekit", {
					cmd = { "sourcekit-lsp" },
					filetypes = { "swift", "objc", "objcpp" },
					root_markers = { "Package.swift", "compile_commands.json", ".git" },
				})
				vim.lsp.enable("sourcekit")
			end

			local ols_bin = vim.fn.executable("ols") == 1 and "ols" or vim.fn.expand("~/ols/ols")
			if vim.fn.executable(ols_bin) == 1 then
				vim.lsp.config("ols", {
					cmd = { ols_bin },
					filetypes = { "odin" },
					root_markers = { "ols.json", ".git" },
				})
				vim.lsp.enable("ols")
			end

			vim.diagnostic.config({
				virtual_text = {
					spacing = 4,
					prefix = "●",
					source = "if_many",
				},
				signs = {
					text = {
						[vim.diagnostic.severity.ERROR] = " ",
						[vim.diagnostic.severity.WARN] = " ",
						[vim.diagnostic.severity.INFO] = " ",
						[vim.diagnostic.severity.HINT] = "󰌵 ",
					},
				},
				underline = true,
				update_in_insert = false,
				severity_sort = true,
				float = {
					border = "rounded",
					source = true,
					header = "",
					prefix = "",
				},
			})

			if vim.lsp.document_color then
				local color_ns = vim.api.nvim_create_namespace("user_lsp_document_color")
				local last_tick = {}
				local hl_cache = {}

				local function parse_hex(hex)
					local r, g, b = hex:match("^#(%x%x)(%x%x)(%x%x)$")
					if not (r and g and b) then
						return nil
					end
					return { tonumber(r, 16), tonumber(g, 16), tonumber(b, 16) }
				end

				local function blend(c1, c2, alpha)
					return {
						math.floor(c1[1] * alpha + c2[1] * (1 - alpha) + 0.5),
						math.floor(c1[2] * alpha + c2[2] * (1 - alpha) + 0.5),
						math.floor(c1[3] * alpha + c2[3] * (1 - alpha) + 0.5),
					}
				end

				local function to_hex(rgb)
					return string.format("#%02x%02x%02x", rgb[1], rgb[2], rgb[3])
				end

				local function render_doc_color(bufnr, range, hex_code)
					if not vim.api.nvim_buf_is_valid(bufnr) then
						return
					end
					local tick = vim.b[bufnr].changedtick
					if last_tick[bufnr] ~= tick then
						vim.api.nvim_buf_clear_namespace(bufnr, color_ns, 0, -1)
						last_tick[bufnr] = tick
					end

					local rgb = parse_hex(hex_code)
					if not rgb then
						return
					end

					local is_noir = (vim.g.colors_name == "noir")
					local theme_tag = is_noir and "noir" or "gruv"
					local hl_name = "UserDocColor_" .. theme_tag .. "_" .. hex_code:sub(2)

					if not hl_cache[hl_name] then
						local canvas = is_noir and { 0, 0, 0 } or { 40, 40, 40 }
						local bg_rgb = blend(rgb, canvas, 0.28)
						local max_diff = math.max(
							math.abs(bg_rgb[1] - canvas[1]),
							math.abs(bg_rgb[2] - canvas[2]),
							math.abs(bg_rgb[3] - canvas[3])
						)
						if max_diff < 14 then
							bg_rgb = is_noir and { 24, 24, 24 } or { 56, 53, 51 }
						end

						local is_near_black = rgb[1] < 32 and rgb[2] < 32 and rgb[3] < 32
						local fg_rgb = is_near_black and { 212, 212, 212 } or blend(rgb, { 255, 255, 255 }, 0.35)

						hl_cache[hl_name] = pcall(vim.api.nvim_set_hl, 0, hl_name, {
							fg = to_hex(fg_rgb),
							bg = to_hex(bg_rgb),
						})
					end

					if hl_cache[hl_name] then
						vim.api.nvim_buf_set_extmark(bufnr, color_ns, range.start_row, range.start_col, {
							end_row = range.end_row,
							end_col = range.end_col,
							hl_group = hl_name,
							priority = 200,
							strict = false,
							right_gravity = false,
							end_right_gravity = false,
						})
					end
				end

				local cleanup_group = vim.api.nvim_create_augroup("user_doc_color_cleanup", { clear = true })
				vim.api.nvim_create_autocmd("ColorScheme", {
					group = cleanup_group,
					callback = function()
						hl_cache = {}
						last_tick = {}
					end,
				})
				vim.api.nvim_create_autocmd({ "LspDetach", "BufWipeout" }, {
					group = cleanup_group,
					callback = function(ev)
						if vim.api.nvim_buf_is_valid(ev.buf) then
							vim.api.nvim_buf_clear_namespace(ev.buf, color_ns, 0, -1)
						end
						last_tick[ev.buf] = nil
					end,
				})

				vim.lsp.document_color.enable(true, nil, { style = render_doc_color })
			end

			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
				callback = function(event)
					local function map(keys, func, desc, mode)
						vim.keymap.set(mode or "n", keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
					end

					map("gd", vim.lsp.buf.definition, "Go to Definition")
					map("gD", vim.lsp.buf.declaration, "Go to Declaration")
					map("gi", vim.lsp.buf.implementation, "Go to Implementation")
					map("gr", vim.lsp.buf.references, "Find References")
					map("gt", vim.lsp.buf.type_definition, "Go to Type Definition")

					map("K", function() vim.lsp.buf.hover({ border = "rounded" }) end, "Hover Documentation")
					map("<C-k>", function() vim.lsp.buf.signature_help({ border = "rounded" }) end, "Signature Help", "i")

					map("<leader>ca", vim.lsp.buf.code_action, "Code Action", { "n", "v" })
					map("<leader>rn", vim.lsp.buf.rename, "Rename Symbol")
					map("<leader>cl", vim.lsp.codelens.run, "Run Code Lens")
					map("<leader>ld", vim.diagnostic.open_float, "Show Diagnostic")

					map("<leader>ws", vim.lsp.buf.workspace_symbol, "Workspace Symbols")
					map("<leader>wa", vim.lsp.buf.add_workspace_folder, "Add Workspace Folder")
					map("<leader>wr", vim.lsp.buf.remove_workspace_folder, "Remove Workspace Folder")
					map("<leader>li", "<cmd>checkhealth vim.lsp<cr>", "LSP Health Info")

					map("<leader>lh", function()
						local filter = { bufnr = event.buf }
						vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
					end, "Toggle Inlay Hints")

					local client = vim.lsp.get_client_by_id(event.data.client_id)
					local ft = vim.bo[event.buf].filetype
					if client and client:supports_method("textDocument/inlayHint") and (ft == "c" or ft == "cpp") then
						vim.lsp.inlay_hint.enable(true, { bufnr = event.buf })
					end
				end,
			})

			-- Format Swift buffers on save without stacking autocmds
			vim.api.nvim_create_autocmd("BufWritePre", {
				group = vim.api.nvim_create_augroup("user_swift_format", { clear = true }),
				pattern = { "*.swift" },
				callback = function(ev)
					vim.lsp.buf.format({ bufnr = ev.buf, async = false })
				end,
			})
		end,
	},
}
