-- Pick the project's virtualenv so pyright can resolve installed packages.
local function find_python(root)
  local venv = os.getenv "VIRTUAL_ENV"
  if venv and vim.fn.executable(venv .. "/bin/python") == 1 then
    return venv .. "/bin/python"
  end
  if root then
    for _, dir in ipairs { ".venv", "venv", "env" } do
      local python = root .. "/" .. dir .. "/bin/python"
      if vim.fn.executable(python) == 1 then
        return python
      end
    end
  end
  return nil
end

return {
  before_init = function(_, config)
    local python = find_python(config.root_dir)
    if python then
      config.settings.python.pythonPath = python
    end
  end,
  settings = {
    pyright = {
      -- Using Ruff's import organizer
      disableOrganizeImports = true,
    },
    python = {
      analysis = {
        -- Ignore all files for analysis to exclusively use Ruff for linting
        ignore = { "*" },
        typeCheckingMode = "off",
      },
    },
  },
}
