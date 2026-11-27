local augroup = vim.api.nvim_create_augroup("UserAutocommands", { clear = true })
local utils = require "utils"

-- Prevent CPU/RAM spikes when opening very large files (logs, generated files, etc.)
vim.api.nvim_create_autocmd("BufReadPre", {
  group = augroup,
  callback = function(event)
    if utils.is_large_file(event.buf) then
      vim.bo[event.buf].swapfile = false
      vim.bo[event.buf].undofile = false
      vim.opt_local.foldmethod = "manual"
      vim.opt_local.foldenable = false
      vim.opt_local.syntax = "off"
    end
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = { "qf", "help", "man", "lspinfo", "checkhealth" },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = event.buf, silent = true })
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  callback = function()
    vim.opt_local.formatoptions:remove { "c", "r", "o" }
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = { "gitcommit", "markdown" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
  end,
})

-- Automatically close tab/vim when nvim-tree is the last window in the tab
vim.api.nvim_create_autocmd("BufEnter", {
  group = augroup,
  nested = true,
  callback = function()
    if vim.fn.winnr "$" == 1 and vim.bo.filetype == "NvimTree" then
      vim.cmd "quit"
    end
  end,
})

vim.api.nvim_create_autocmd("VimResized", {
  group = augroup,
  callback = function()
    vim.cmd "tabdo wincmd ="
  end,
})

-- Restore last cursor position when reopening a file
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup,
  callback = function(event)
    local buf = event.buf
    if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].buftype ~= "" then
      return
    end
    local ft = vim.bo[buf].filetype
    if ft:match "commit" or ft:match "rebase" then
      return
    end
    local mark = vim.api.nvim_buf_get_mark(buf, '"')
    local lcount = vim.api.nvim_buf_line_count(buf)
    if mark[1] > 1 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

local is_remote = (os.getenv "SSH_TTY" or os.getenv "SSH_CONNECTION") ~= nil

vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup,
  callback = function()
    (vim.hl or vim.highlight).on_yank { higroup = "Visual", timeout = 200 }
    if is_remote and vim.v.event.operator == "y" and vim.v.event.regname == "" then
      local lines = vim.v.event.regcontents
      if lines and #lines > 0 then
        require("vim.ui.clipboard.osc52").copy "+"(lines)
      end
    end
  end,
})

vim.api.nvim_create_autocmd("SessionLoadPost", {
  group = augroup,
  callback = function()
    vim.schedule(function()
      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_valid(buf) and vim.api.nvim_buf_is_loaded(buf) then
          if vim.bo[buf].buftype == "" and vim.bo[buf].filetype == "" then
            vim.api.nvim_buf_call(buf, function()
              vim.cmd "filetype detect"
            end)
          end
        end
      end
    end)
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = { "cpp" },
  callback = function()
    if vim.fn.executable "cppman" == 1 then
      vim.opt_local.keywordprg = "cppman"
    end
  end,
})
