local M = {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    spec = {
      { "<leader>a", group = "Tabs" },
      { "<leader>aN", "<cmd>tabnew %<CR>", desc = "New tab (current file)" },
      { "<leader>ah", "<cmd>-tabmove<CR>", desc = "Move tab left" },
      { "<leader>al", "<cmd>+tabmove<CR>", desc = "Move tab right" },
      { "<leader>an", "<cmd>$tabnew<CR>", desc = "New empty tab" },
      { "<leader>ao", "<cmd>tabonly<CR>", desc = "Close other tabs" },
      { "<leader>;", "<cmd>tabnew | terminal<CR>", desc = "Terminal tab" },
      { "<leader>b", group = "Buffers / Build" },
      { "<leader>f", group = "Find / File" },
      { "<leader>g", group = "Git" },
      { "<leader>l", group = "LSP" },
      { "<leader>r", group = "Run" },
    },
    plugins = {
      marks = true,
      registers = true,
      spelling = {
        enabled = true,
        suggestions = 20,
      },
      presets = {
        operators = false,
        motions = false,
        text_objects = false,
        windows = false,
        nav = false,
        z = false,
        g = false,
      },
    },
    win = {
      padding = { 2, 2, 2, 2 },
      border = "rounded",
    },
    show_help = false,
    show_keys = false,
    disable = {
      buftypes = {},
      filetypes = { "TelescopePrompt" },
    },
  },
}

return M
