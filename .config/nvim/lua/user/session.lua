local M = {
  "rmagatti/auto-session",
  lazy = false,
}

function M.config()
  local utils = require "utils"

  require("auto-session").setup {
    log_level = "error",
    root_dir = vim.fn.stdpath "data" .. "/sessions/",
    enabled = true,
    auto_save = true,
    auto_restore = true,
    suppressed_dirs = { vim.fn.expand "~", "/" },
    pre_save_cmds = {
      function()
        utils.close_terminal_buffers()
        return true
      end,
    },
  }
end

return M
