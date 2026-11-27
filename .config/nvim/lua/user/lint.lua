local M = {
  "mfussenegger/nvim-lint",
  event = { "BufReadPost", "BufWritePost" },
}

function M.config()
  local lint = require "lint"
  local utils = require "utils"

  -- Python (ruff), Bash (bashls + shellcheck), and C/C++ (clangd --clang-tidy)
  -- are linted directly by their LSPs; nvim-lint handles standalone linters.
  lint.linters_by_ft = {
    make = { "checkmake" },
    markdown = { "markdownlint-cli2" },
  }

  local augroup = vim.api.nvim_create_augroup("UserNvimLint", { clear = true })
  vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, {
    group = augroup,
    callback = function(event)
      if utils.is_large_file(event.buf) then
        return
      end
      local names = lint.linters_by_ft[vim.bo[event.buf].filetype]
      if not names then
        return
      end
      local available = vim.tbl_filter(function(name)
        local linter = lint.linters[name]
        local cmd = type(linter) == "table" and linter.cmd or name
        return type(cmd) == "function" or vim.fn.executable(cmd) == 1
      end, names)
      if #available > 0 then
        lint.try_lint(available)
      end
    end,
  })
end

return M
