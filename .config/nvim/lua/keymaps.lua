local keymap = vim.keymap.set
local utils = require "utils"
local opts = { silent = true }

-- Leader keys
keymap("", "<Space>", "<Nop>", opts)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Better window navigation
keymap("n", "<C-h>", "<C-w>h", opts)
keymap("n", "<C-j>", "<C-w>j", opts)
keymap("n", "<C-k>", "<C-w>k", opts)
keymap("n", "<C-l>", "<C-w>l", opts)

-- Resize splits with arrows
keymap("n", "<C-Up>", "<cmd>resize -2<CR>", opts)
keymap("n", "<C-Down>", "<cmd>resize +2<CR>", opts)
keymap("n", "<C-Left>", "<cmd>vertical resize -2<CR>", opts)
keymap("n", "<C-Right>", "<cmd>vertical resize +2<CR>", opts)

-- Navigate buffers
keymap("n", "<S-l>", "<cmd>bnext<CR>", opts)
keymap("n", "<S-h>", "<cmd>bprevious<CR>", opts)

-- Close buffer without breaking layout
keymap("n", "<S-q>", "<cmd>Bdelete!<CR>", opts)

-- Clear search highlights
keymap("n", "<leader>h", "<cmd>nohlsearch<CR>", { silent = true, desc = "Clear search highlight" })

-- Paste without yanking replaced text in visual mode
keymap("v", "p", "P", opts)

-- Exit insert mode
keymap("i", "jk", "<ESC>", opts)

-- Stay in visual mode when indenting
keymap("v", "<", "<gv", opts)
keymap("v", ">", ">gv", opts)

-- Native commenting (Neovim 0.10+ built-in gcc / gc)
keymap("n", "<leader>/", "gcc", { remap = true, silent = true, desc = "Toggle comment line" })
keymap("x", "<leader>/", "gc", { remap = true, silent = true, desc = "Toggle comment selection" })

-- File write / quit
keymap("n", "<leader>fs", "<cmd>w<CR>", { silent = true, desc = "Save file" })
keymap("n", "<leader>fw", ":w ", { desc = "Save file as..." })
keymap("n", "<leader>q", function()
  utils.close_terminal_buffers()
  vim.cmd "confirm qall"
end, { silent = true, desc = "Quit all" })

-- Splits and appearance
keymap("n", "<leader>v", "<cmd>vsplit<CR>", { silent = true, desc = "Vertical split" })
keymap("n", "<leader>bl", "<cmd>set background=light<CR>", { silent = true, desc = "Light background" })

-- Build in container
keymap("n", "<leader>bd", "<cmd>BuildInContainer<CR>", { silent = true, desc = "Build in container" })
keymap("n", "<leader>br", "<cmd>BuildContainerLogs<CR>", { silent = true, desc = "Build container logs" })

-- Python execution
keymap("n", "<leader>rp", function()
  vim.cmd "write"
  vim.cmd("!python3 " .. vim.fn.shellescape(vim.fn.expand "%"))
end, { silent = true, desc = "Run Python file" })

keymap("n", "<leader>rpa", function()
  vim.cmd "write"
  local args = vim.fn.input "Arguments: "
  vim.cmd("!python3 " .. vim.fn.shellescape(vim.fn.expand "%") .. " " .. args)
end, { silent = true, desc = "Run Python file with args" })
