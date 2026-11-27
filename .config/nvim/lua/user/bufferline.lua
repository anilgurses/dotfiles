local M = {
  "akinsho/bufferline.nvim",
  event = { "BufReadPre", "BufAdd", "BufNew" },
  dependencies = {
    "famiu/bufdelete.nvim",
    "nvim-tree/nvim-web-devicons",
  },
  opts = {
    options = {
      close_command = "Bdelete! %d",
      right_mouse_command = "Bdelete! %d",
      offsets = { { filetype = "NvimTree", text = "", padding = 1 } },
      separator_style = "thin",
    },
  },
}

return M
