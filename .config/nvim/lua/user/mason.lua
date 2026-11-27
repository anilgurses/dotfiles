local M = {
  "mason-org/mason.nvim",
  cmd = { "Mason", "MasonInstall", "MasonUpdate", "MasonToolsInstall" },
  event = { "BufReadPre", "BufNewFile" },
  dependencies = {
    { "mason-org/mason-lspconfig.nvim", lazy = true },
    { "WhoIsSethDaniel/mason-tool-installer.nvim", lazy = true },
  },
}

function M.config()
  require("mason").setup {
    ui = {
      border = "none",
      icons = {
        package_installed = "◍",
        package_pending = "◍",
        package_uninstalled = "◍",
      },
    },
    log_level = vim.log.levels.INFO,
    max_concurrent_installers = 4,
  }

  require("mason-lspconfig").setup {
    ensure_installed = require("utils").servers,
    automatic_enable = false,
  }

  -- Formatters and linters used by conform.nvim, nvim-lint, and bashls.
  require("mason-tool-installer").setup {
    ensure_installed = {
      "ruff",
      "shfmt",
      "shellcheck",
      "clang-format",
      "checkmake",
      "prettier",
      "markdownlint-cli2",
      "stylua",
    },
    run_on_start = true,
    start_delay = 3000,
    auto_update = false,
    debounce_hours = 24,
  }
end

return M
