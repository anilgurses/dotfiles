local parsers = {
  "lua",
  "markdown",
  "markdown_inline",
  "bash",
  "python",
  "cpp",
  "c",
  "cmake",
  "make",
  "dockerfile",
  "devicetree",
  "go",
  "html",
  "matlab",
  "systemverilog",
  "proto",
  "yaml",
  "vim",
  "vimdoc",
  "query",
}

local highlight_disabled = {
  css = true,
}

local indent_disabled = {
  css = true,
  python = true,
}

local M = {
  "nvim-treesitter/nvim-treesitter",
  branch = "main", -- master is archived and broken on Neovim 0.12
  lazy = false,
  build = ":TSUpdate",
}

function M.config()
  local ts = require "nvim-treesitter"
  local utils = require "utils"
  ts.setup {}

  -- Only request installation for parsers that are not already installed.
  local missing = vim.tbl_filter(function(lang)
    return not pcall(vim.treesitter.language.inspect, lang)
  end, parsers)
  if #missing > 0 then
    ts.install(missing)
  end

  local augroup = vim.api.nvim_create_augroup("UserTreesitter", { clear = true })
  vim.api.nvim_create_autocmd("FileType", {
    group = augroup,
    callback = function(args)
      if utils.is_large_file(args.buf) then
        return
      end
      local ft = vim.bo[args.buf].filetype
      local lang = vim.treesitter.language.get_lang(ft)
      if not lang or highlight_disabled[lang] then
        return
      end
      if not pcall(vim.treesitter.start, args.buf, lang) then
        return
      end
      if not indent_disabled[lang] then
        vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end
    end,
  })
end

return M
