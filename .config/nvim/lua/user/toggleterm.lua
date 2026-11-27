local lazygit

local M = {
  "akinsho/toggleterm.nvim",
  cmd = "ToggleTerm",
  keys = {
    { "<C-\\>", desc = "Toggle terminal" },
    { "<leader>t", "<cmd>ToggleTerm<CR>", desc = "Toggle terminal" },
    {
      "<leader>gg",
      function()
        if not lazygit then
          local Terminal = require("toggleterm.terminal").Terminal
          lazygit = Terminal:new { cmd = "lazygit", hidden = true }
        end
        lazygit:toggle()
      end,
      desc = "Toggle Lazygit",
    },
  },
}

function M.config()
  require("toggleterm").setup {
    size = 20,
    open_mapping = [[<C-\>]],
    hide_numbers = true,
    shade_terminals = true,
    shading_factor = 2,
    start_in_insert = true,
    insert_mappings = true,
    persist_size = true,
    direction = "float",
    close_on_exit = true,
    shell = vim.o.shell,
    float_opts = {
      border = "curved",
    },
  }

  local augroup = vim.api.nvim_create_augroup("UserToggleTerm", { clear = true })
  vim.api.nvim_create_autocmd("TermOpen", {
    group = augroup,
    pattern = "term://*",
    callback = function(event)
      local map = function(lhs, rhs)
        vim.keymap.set("t", lhs, rhs, { buffer = event.buf, silent = true })
      end
      map("<C-h>", [[<C-\><C-n><C-w>h]])
      map("<C-j>", [[<C-\><C-n><C-w>j]])
      map("<C-k>", [[<C-\><C-n><C-w>k]])
      map("<C-l>", [[<C-\><C-n><C-w>l]])
    end,
  })
end

return M
