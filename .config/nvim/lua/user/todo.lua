local M = {
  "folke/todo-comments.nvim",
  dependencies = { "nvim-lua/plenary.nvim" },
  event = { "BufReadPost", "BufNewFile" },
  opts = {
    highlight = {
      multiline = false,
      max_line_len = 400,
      throttle = 200,
    },
  },
}

return M
