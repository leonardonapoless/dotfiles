return {
	"p00f/clangd_extensions.nvim",
	ft = { "c", "cpp", "objc", "objcpp", "cuda" },
	dependencies = { "neovim/nvim-lspconfig" },
	config = function()
		require("clangd_extensions").setup({
			ast = {
				role_icons = {
					type = "T",
					declaration = "D",
					expression = "E",
					statement = ";",
					specifier = "S",
					["template argument"] = "t",
				},
				kind_icons = {
					Compound = "C",
					Recovery = "R",
					TranslationUnit = "U",
					PackExpansion = "P",
					TemplateTypeParm = "T",
					TemplateTemplateParm = "T",
					TemplateParamObject = "T",
				},
			},
			memory_usage = { border = "rounded" },
			symbol_info = { border = "rounded" },
		})

		vim.filetype.add({
			extension = { jucer = "xml" },
			pattern = {
				[".*JUCE.*%.h"] = "cpp",
				[".*JUCE.*%.cpp"] = "cpp",
				["JuceHeader.h"] = "cpp",
			},
		})

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("user_juce", { clear = true }),
			pattern = { "cpp", "c" },
			callback = function(ev)
				local function jmap(lhs, rhs, desc)
					vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, silent = true, desc = desc })
				end

				jmap("<leader>Jh", "<cmd>ClangdSwitchSourceHeader<cr>", "Switch header/source")
				jmap("<leader>Ja", "<cmd>ClangdAST<cr>", "View AST")
				jmap("<leader>Ji", function()
					local filter = { bufnr = ev.buf }
					vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
				end, "Toggle inlay hints")
				jmap("<leader>Jm", "<cmd>ClangdMemoryUsage<cr>", "Memory usage")
				jmap("<leader>Jt", "<cmd>ClangdTypeHierarchy<cr>", "Type hierarchy")
				jmap("<leader>Js", "<cmd>ClangdSymbolInfo<cr>", "Symbol info")

				jmap("<leader>Jb", function()
					local root = vim.fn.getcwd()
					if vim.fn.filereadable(root .. "/CMakeLists.txt") == 1 then
						vim.cmd("!cmake --build build --config Release -j4")
					elseif vim.fn.isdirectory(root .. "/Builds/MacOSX") == 1 then
						vim.cmd("!xcodebuild -project Builds/MacOSX/*.xcodeproj -configuration Release -jobs 4")
					else
						vim.notify("No CMake or Xcode project found", vim.log.levels.WARN)
					end
				end, "JUCE: Build")

				jmap("<leader>Jg", function()
					local root = vim.fn.getcwd()
					if vim.fn.filereadable(root .. "/CMakeLists.txt") ~= 1 then
						vim.notify("No CMakeLists.txt found", vim.log.levels.WARN)
						return
					end
					local generator = vim.fn.executable("ninja") == 1 and "Ninja" or "Unix Makefiles"
					vim.cmd(
						"!cmake -B build -G "
							.. vim.fn.shellescape(generator)
							.. " -DCMAKE_EXPORT_COMPILE_COMMANDS=ON -DCMAKE_BUILD_TYPE=Release"
					)
					vim.fn.system({ "ln", "-sf", "build/compile_commands.json", root })
					vim.notify("Generated compile_commands.json", vim.log.levels.INFO)
					require("remap_tools").restart_lsp("clangd")
				end, "JUCE: Generate & restart LSP")

				jmap("<leader>Jr", function()
					local standalone = vim.fn.glob(vim.fn.getcwd() .. "/build/**/*_Standalone", true, true)
					if #standalone > 0 then
						vim.system({ standalone[1] }, { detach = true })
					else
						vim.notify("No standalone build found. Build first with <leader>Jb", vim.log.levels.WARN)
					end
				end, "JUCE: Run standalone")

				jmap("<leader>Jc", "<cmd>!cmake --build build --target clean<cr>", "JUCE: Clean")
				jmap("<leader>Jd", function() vim.ui.open("https://docs.juce.com/master/classes.html") end, "JUCE: Docs")

				jmap("<leader>Jp", function()
					local jucer = vim.fn.glob("*.jucer", false, true)
					if #jucer > 0 then
						vim.system({ "open", "-a", "Projucer", jucer[1] }, { detach = true })
					else
						vim.notify("No .jucer file found", vim.log.levels.WARN)
					end
				end, "JUCE: Projucer")

				jmap("<leader>Jv", function()
					local vst3 = vim.fn.glob(vim.fn.getcwd() .. "/build/**/*.vst3", true, true)
					if #vst3 > 0 then
						vim.cmd("!pluginval --validate " .. vim.fn.shellescape(vst3[1]))
					else
						vim.notify("No VST3 found to validate", vim.log.levels.WARN)
					end
				end, "JUCE: Validate plugin")
			end,
		})
	end,
}
