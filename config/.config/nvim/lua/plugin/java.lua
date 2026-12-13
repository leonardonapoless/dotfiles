return {
	"mfussenegger/nvim-jdtls",
	ft = "java",
	config = function()
		local function setup_jdtls()
			local jdtls = require("jdtls")

			local root_markers = { "gradlew", "mvnw", "pom.xml", "build.gradle", "build.gradle.kts", ".git" }
			local root_dir = require("jdtls.setup").find_root(root_markers)
			if not root_dir or root_dir == "" then
				root_dir = vim.fn.expand("%:p:h")
			end

			local project_name = vim.fn.fnamemodify(root_dir, ":p:h:t")
			local workspace_dir = vim.fn.stdpath("data") .. "/jdtls-workspace/" .. project_name

			-- Mason v2 install path resolution
			local jdtls_path = vim.fn.stdpath("data") .. "/mason/packages/jdtls"
			if vim.fn.isdirectory(jdtls_path) == 0 then
				return
			end

			local launcher_jar = vim.fn.glob(jdtls_path .. "/plugins/org.eclipse.equinox.launcher_*.jar")
			if launcher_jar == "" then
				return
			end

			local config_dir
			if vim.fn.has("mac") == 1 then
				config_dir = jdtls_path .. "/config_mac"
			elseif vim.fn.has("unix") == 1 then
				config_dir = jdtls_path .. "/config_linux"
			else
				config_dir = jdtls_path .. "/config_win"
			end

			local lombok_jar = jdtls_path .. "/lombok.jar"
			local lombok_agent = vim.fn.filereadable(lombok_jar) == 1 and { "-javaagent:" .. lombok_jar } or {}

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

			local formatter_path = vim.fn.stdpath("config") .. "/java-formatter.xml"
			local format_cfg = { enabled = true }
			if vim.fn.filereadable(formatter_path) == 1 then
				format_cfg.settings = {
					url = formatter_path,
					profile = "GoogleStyle",
				}
			end

			local config = {
				cmd = vim.list_extend({
					"java",
					"-Declipse.application=org.eclipse.jdt.ls.core.id1",
					"-Dosgi.bundles.defaultStartLevel=4",
					"-Declipse.product=org.eclipse.jdt.ls.core.product",
					"-Dlog.protocol=true",
					"-Dlog.level=ALL",
					"-Xmx2g",
					"--add-modules=ALL-SYSTEM",
					"--add-opens", "java.base/java.util=ALL-UNNAMED",
					"--add-opens", "java.base/java.lang=ALL-UNNAMED",
				}, lombok_agent),
				root_dir = root_dir,
				capabilities = capabilities,
				settings = {
					java = {
						signatureHelp = { enabled = true },
						contentProvider = { preferred = "fernflower" },
						completion = {
							favoriteStaticMembers = {
								"org.junit.Assert.*",
								"org.junit.jupiter.api.Assertions.*",
								"org.hamcrest.MatcherAssert.assertThat",
								"org.hamcrest.Matchers.*",
								"org.hamcrest.CoreMatchers.*",
								"org.mockito.Mockito.*",
								"java.util.Objects.requireNonNull",
								"java.util.Objects.requireNonNullElse",
								"java.util.Collections.*",
								"java.util.stream.Collectors.*",
							},
							filteredTypes = {
								"com.sun.*",
								"io.micrometer.shaded.*",
								"java.awt.*",
								"jdk.*",
								"sun.*",
							},
							importOrder = { "java", "javax", "org", "com" },
							maxResults = 0,
							enabled = true,
							guessMethodArguments = true,
							chainCompletion = { enabled = true },
							postfix = { enabled = true },
						},
						sources = {
							organizeImports = { starThreshold = 9999, staticStarThreshold = 9999 },
						},
						codeGeneration = {
							toString = {
								template = "${object.className}{${member.name()}=${member.value}, ${otherMembers}}",
							},
							hashCodeEquals = { useJava7Objects = true },
							useBlocks = true,
						},
						configuration = {
							updateBuildConfiguration = "interactive",
							runtimes = {},
						},
						format = format_cfg,
						implementationsCodeLens = { enabled = true },
						referencesCodeLens = { enabled = true },
						saveActions = { organizeImports = true },
					},
				},
				init_options = {
					bundles = {},
					extendedClientCapabilities = { progressReportProvider = true },
				},
				on_attach = function(_, bufnr)
					local function jmap(mode, lhs, rhs, desc)
						vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = "Java: " .. desc })
					end

					jmap("n", "<leader>jo", function()
						vim.cmd("w")
						jdtls.organize_imports()
					end, "Organize imports")
					jmap("n", "<leader>jv", jdtls.extract_variable, "Extract variable")
					jmap("v", "<leader>jv", function() jdtls.extract_variable(true) end, "Extract variable")
					jmap("n", "<leader>jc", jdtls.extract_constant, "Extract constant")
					jmap("v", "<leader>jc", function() jdtls.extract_constant(true) end, "Extract constant")
					jmap("v", "<leader>jm", function() jdtls.extract_method(true) end, "Extract method")
					jmap("n", "<leader>jt", jdtls.test_class, "Test class")
					jmap("n", "<leader>jT", jdtls.test_nearest_method, "Test nearest method")
					jmap("n", "<leader>jr", vim.lsp.buf.rename, "Rename symbol")
					jmap("n", "<leader>jf", function() vim.lsp.buf.format({ async = true }) end, "Format code")
					jmap("n", "<leader>jg", function()
						vim.lsp.buf.code_action({
							filter = function(action)
								return string.match(action.title, "^Generate")
							end,
							apply = true,
						})
					end, "Generate code")
				end,
			}

			vim.list_extend(config.cmd, {
				"-jar", launcher_jar,
				"-configuration", config_dir,
				"-data", workspace_dir,
			})

			jdtls.start_or_attach(config)
		end

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("user_jdtls", { clear = true }),
			pattern = "java",
			callback = setup_jdtls,
		})
		if vim.bo.filetype == "java" then
			setup_jdtls()
		end
	end,
}
