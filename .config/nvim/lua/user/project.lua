local M = {
  "ahmedkhalf/project.nvim",
  event = "VeryLazy",
}

function M.config()
  require("project_nvim").setup {
    detection_methods = { "pattern" },
    patterns = { ".git", "Makefile", "CMakeLists.txt", "package.json" },
  }
end

return M
