local uv = vim.uv or vim.loop
local lazypath = vim.fn.stdpath "data" .. "/lazy/lazy.nvim"
if not uv.fs_stat(lazypath) then
  vim.fn.system {
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  }
end
vim.opt.rtp:prepend(lazypath)

vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("lazy").setup("user", {
  install = { colorscheme = { require("user.colorscheme").name } },
  defaults = { lazy = true, version = false },
  -- Keep lockfile machine-local to avoid cross-machine migration breakage.
  lockfile = vim.fn.stdpath "state" .. "/lazy-lock.json",
  ui = { wrap = true },
  checker = { enabled = false, notify = false },
  change_detection = { enabled = false, notify = false },
  debug = false,
  performance = {
    rtp = {
      disabled_plugins = {
        "gzip",
        "matchit",
        "matchparen",
        "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
