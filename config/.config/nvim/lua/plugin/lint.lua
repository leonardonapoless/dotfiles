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

    local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })
    vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
      group = lint_augroup,
      callback = function()
        local ft = vim.bo.filetype
        local linters = lint.linters_by_ft[ft]
        if linters then
          local names = {}
          for _, linter in ipairs(linters) do
            local cmd = (type(linter) == "table" and linter.cmd) or linter
            if vim.fn.executable(cmd) == 1 then
              table.insert(names, linter)
            end
          end
          if #names > 0 then
            lint.try_lint(names)
          end
        end
      end,
    })
  end,
}
