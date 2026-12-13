return {
	"mfussenegger/nvim-lint",
	event = { "BufReadPre", "BufNewFile" },
	config = function()
		local lint = require("lint")
		lint.linters_by_ft = {
			javascript = { "eslint_d" },
			typescript = { "eslint_d" },
			javascriptreact = { "eslint_d" },
			typescriptreact = { "eslint_d" },
		}

		vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
			group = vim.api.nvim_create_augroup("user_lint", { clear = true }),
			callback = function()
				local linters = lint.linters_by_ft[vim.bo.filetype]
				if not linters then
					return
				end
				local available = {}
				for _, linter in ipairs(linters) do
					local cmd = (type(linter) == "table" and linter.cmd) or linter
					if vim.fn.executable(cmd) == 1 then
						table.insert(available, linter)
					end
				end
				if #available > 0 then
					lint.try_lint(available)
				end
			end,
		})
	end,
}
