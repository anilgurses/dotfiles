local M = {
  "lukas-reineke/indent-blankline.nvim",
  main = "ibl",
  event = { "BufReadPost", "BufNewFile" },
  opts = {
    enabled = true,
    debounce = 200,
    indent = {
      char = "│",
    },
    scope = {
      enabled = true,
      show_start = false,
      show_end = false,
    },
    exclude = {
      filetypes = {
        "help",
        "alpha",
        "dashboard",
        "lazy",
        "NvimTree",
        "Trouble",
        "text",
      },
      buftypes = {
        "terminal",
        "nofile",
      },
    },
  },
}

return M
