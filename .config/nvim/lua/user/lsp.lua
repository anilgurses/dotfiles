local M = {
  "neovim/nvim-lspconfig",
  event = { "BufReadPre", "BufNewFile" },
  dependencies = {
    "mason-org/mason.nvim",
    "saghen/blink.cmp",
  },
}

local function lsp_keymaps(bufnr)
  local map = function(lhs, rhs, desc)
    vim.keymap.set("n", lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
  end

  map("gD", vim.lsp.buf.declaration, "Go to declaration")
  map("gd", vim.lsp.buf.definition, "Go to definition")
  map("<C-LeftMouse>", "<LeftMouse><cmd>lua vim.lsp.buf.definition()<CR>", "Go to definition (Ctrl+click)")
  map("K", vim.lsp.buf.hover, "Hover documentation")
  map("gI", vim.lsp.buf.implementation, "Go to implementation")
  map("gr", vim.lsp.buf.references, "List references")
  map("gl", vim.diagnostic.open_float, "Line diagnostics")
  map("<leader>li", "<cmd>LspInfo<CR>", "LSP Info")
  map("<leader>lI", "<cmd>Mason<CR>", "Mason")
  map("<leader>la", vim.lsp.buf.code_action, "Code action")
  map("<leader>lj", function()
    vim.diagnostic.jump { count = 1, float = true }
  end, "Next diagnostic")
  map("<leader>lk", function()
    vim.diagnostic.jump { count = -1, float = true }
  end, "Previous diagnostic")
  map("<leader>lr", vim.lsp.buf.rename, "Rename symbol")
  map("<leader>ls", vim.lsp.buf.signature_help, "Signature help")
  map("<leader>lq", vim.diagnostic.setloclist, "Diagnostics to loclist")
end

function M.config()
  vim.lsp.log.set_level "error"

  local capabilities = require("blink.cmp").get_lsp_capabilities()
  capabilities.textDocument.completion.completionItem.snippetSupport = true
  capabilities.textDocument.foldingRange = {
    dynamicRegistration = false,
    lineFoldingOnly = true,
  }
  -- Disable recursive libuv/inotify file watchers across large project trees.
  capabilities.workspace = vim.tbl_deep_extend("force", capabilities.workspace or {}, {
    didChangeWatchedFiles = {
      dynamicRegistration = false,
    },
  })

  local augroup = vim.api.nvim_create_augroup("UserLspAttach", { clear = true })
  vim.api.nvim_create_autocmd("LspAttach", {
    group = augroup,
    callback = function(event)
      local client = vim.lsp.get_client_by_id(event.data.client_id)
      if client and (client.name == "ts_ls" or client.name == "lua_ls") then
        client.server_capabilities.documentFormattingProvider = false
      end
      lsp_keymaps(event.buf)
    end,
  })

  local use_native = vim.lsp.config ~= nil
  local lspconfig = not use_native and require "lspconfig" or nil

  for _, server in ipairs(require("utils").servers) do
    local opts = {
      capabilities = capabilities,
    }

    server = vim.split(server, "@")[1]

    local ok, conf_opts = pcall(require, "settings." .. server)
    if ok then
      opts = vim.tbl_deep_extend("force", opts, conf_opts)
    end

    if use_native then
      vim.lsp.config(server, opts)
      vim.lsp.enable(server)
    else
      lspconfig[server].setup(opts)
    end
  end
end

return M
