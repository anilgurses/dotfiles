local M = {
  "ellisonleao/gruvbox.nvim",
  lazy = false,
  priority = 1000,
}

-- Alternative themes:
-- local M = { "rebelot/kanagawa.nvim", lazy = false, priority = 1000 }
-- local M = { "sainnhe/gruvbox-material", lazy = false, priority = 1000 }

M.name = "gruvbox"

function M.config()
  require("gruvbox").setup {
    -- "" (default medium), "hard", or "soft"
    contrast = "",
  }
  pcall(vim.cmd.colorscheme, M.name)
end

return M
