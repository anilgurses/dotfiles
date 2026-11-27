local M = {}

local uv = vim.uv or vim.loop

-- List https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md
-- :help lspconfig-all
M.servers = {
  "lua_ls",
  "html",
  "pyright",
  "ruff",
  "bashls",
  "jsonls",
  "yamlls",
  "clangd",
  "cmake",
  "autotools_ls",
  "marksman",
  "dockerls",
  "docker_compose_language_service",
  "opencl_ls",
}

M.LARGE_FILE_BYTES = 512 * 1024 -- 512 KB
M.LARGE_FILE_LINES = 5000

function M.is_large_file(bufnr, max_bytes, max_lines)
  bufnr = bufnr or 0
  if not vim.api.nvim_buf_is_valid(bufnr) then
    return false
  end
  max_bytes = max_bytes or M.LARGE_FILE_BYTES
  max_lines = max_lines or M.LARGE_FILE_LINES

  local name = vim.api.nvim_buf_get_name(bufnr)
  if name ~= "" then
    local stat = uv.fs_stat(name)
    if stat and stat.size > max_bytes then
      return true
    end
  end
  if vim.api.nvim_buf_is_loaded(bufnr) and vim.api.nvim_buf_line_count(bufnr) > max_lines then
    return true
  end
  return false
end

function M.close_terminal_buffers()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buftype == "terminal" then
      pcall(vim.api.nvim_buf_delete, buf, { force = true })
    end
  end
end

return M
