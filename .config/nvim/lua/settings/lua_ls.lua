return {
  settings = {
    Lua = {
      diagnostics = {
        globals = { "vim" },
      },
      workspace = {
        library = {
          [vim.env.VIMRUNTIME .. "/lua"] = true,
          [vim.fn.stdpath "config" .. "/lua"] = true,
        },
        checkThirdParty = false,
        maxPreload = 1000,
        preloadFileSize = 150,
      },
      telemetry = {
        enable = false,
      },
    },
  },
}
