local uv = vim.uv or vim.loop

local project_markers = { "compile_flags.txt", ".clangd", ".git" }
local cmake_markers = { "CMakeLists.txt" }

local function find_compile_commands_dir(root_dir)
  local candidates = {
    root_dir,
    root_dir .. "/build",
    root_dir .. "/host/build",
    root_dir .. "/cmake-build-debug",
    root_dir .. "/cmake-build-release",
    root_dir .. "/build/debug",
    root_dir .. "/build/release",
    -- Out-of-tree database: ~/.cache/nvim/compile_commands/<project dir name>
    vim.fn.stdpath "cache" .. "/compile_commands/" .. vim.fn.fnamemodify(root_dir, ":t"),
  }

  for _, dir in ipairs(candidates) do
    if uv.fs_stat(dir .. "/compile_commands.json") then
      return dir
    end
  end

  return nil
end

-- compile_commands.json generated inside a container (e.g. /home/dev/proj/...)
-- points at paths that don't exist on the host. Detect the container-side
-- project root by matching an entry's file against root_dir.
local function detect_foreign_root(entries, root_dir)
  for _, entry in ipairs(entries) do
    local file = entry.file
    if file and file:sub(1, 1) == "/" then
      if uv.fs_stat(file) then
        return nil
      end
      local parts = vim.split(file, "/", { trimempty = true })
      for i = 2, #parts do
        local suffix = table.concat(parts, "/", i)
        if uv.fs_stat(root_dir .. "/" .. suffix) then
          return "/" .. table.concat(parts, "/", 1, i - 1)
        end
      end
    end
  end
  return nil
end

-- Returns a directory holding a host-path copy of cc_dir/compile_commands.json,
-- or cc_dir itself when no rewrite is needed.
local function remap_compile_commands(cc_dir, root_dir)
  local src = cc_dir .. "/compile_commands.json"
  local ok, entries = pcall(function()
    return vim.json.decode(table.concat(vim.fn.readfile(src), "\n"))
  end)
  if not ok or type(entries) ~= "table" then
    return cc_dir
  end

  local foreign_root = detect_foreign_root(entries, root_dir)
  if not foreign_root or foreign_root == root_dir then
    return cc_dir
  end

  local out_dir = vim.fn.stdpath "cache" .. "/clangd-cdb/" .. vim.fn.sha256(src):sub(1, 16)
  local dst = out_dir .. "/compile_commands.json"
  local src_stat, dst_stat = uv.fs_stat(src), uv.fs_stat(dst)
  if dst_stat and src_stat and dst_stat.mtime.sec >= src_stat.mtime.sec then
    return out_dir
  end

  local content = table.concat(vim.fn.readfile(src), "\n")
  content = content:gsub(vim.pesc(foreign_root), (root_dir:gsub("%%", "%%%%")))
  vim.fn.mkdir(out_dir, "p")
  vim.fn.writefile(vim.split(content, "\n"), dst)
  return out_dir
end

local base_cmd = {
  "clangd",
  "--background-index",
  "--background-index-priority=low",
  "--clang-tidy",
  "--completion-style=detailed",
  "--header-insertion=iwyu",
  "--all-scopes-completion",
  "--function-arg-placeholders",
  "--pch-storage=disk",
  "--malloc-trim",
  "--limit-results=100",
  "--limit-references=200",
  "-j=2",
}

-- Prefer the nearest ancestor that has a compile database (directly or in a
-- build dir). Without one, prefer the repo root over a nested CMakeLists.txt
-- directory, so the generated database is keyed by the project, not a subdir.
local function find_root(fname)
  if not fname or fname == "" then
    return uv.cwd()
  end
  for dir in vim.fs.parents(fname) do
    if find_compile_commands_dir(dir) then
      return dir
    end
  end
  return vim.fs.root(fname, project_markers) or vim.fs.root(fname, cmake_markers)
end

-- Locate the top-level CMake source dir: the root itself, else an immediate
-- subdirectory (e.g. host/) whose CMakeLists.txt declares a project().
local function find_cmake_source_dir(root_dir)
  local function declares_project(dir)
    local path = dir .. "/CMakeLists.txt"
    if not uv.fs_stat(path) then
      return false
    end
    for _, line in ipairs(vim.fn.readfile(path)) do
      if line:lower():match "^%s*project%s*%(" then
        return true
      end
    end
    return false
  end

  if declares_project(root_dir) then
    return root_dir
  end
  for name, kind in vim.fs.dir(root_dir) do
    if kind == "directory" and not name:match "^%." and declares_project(root_dir .. "/" .. name) then
      return root_dir .. "/" .. name
    end
  end
  return nil
end

-- Roots we've already tried to generate for in this session.
local generation_attempted = {}

-- Run `cmake` configure-only into the cache dir to produce compile_commands.json,
-- then restart clangd for that root. Asynchronous; never blocks the editor.
local function generate_compile_commands(root_dir)
  if generation_attempted[root_dir] or vim.fn.executable "cmake" == 0 then
    return
  end
  generation_attempted[root_dir] = true

  local source_dir = find_cmake_source_dir(root_dir)
  if not source_dir then
    return
  end

  local out_dir = vim.fn.stdpath "cache" .. "/compile_commands/" .. vim.fn.fnamemodify(root_dir, ":t")
  vim.fn.mkdir(out_dir, "p")
  vim.notify("clangd: generating compile_commands.json for " .. root_dir, vim.log.levels.INFO)

  vim.system({
    "cmake",
    "-S", source_dir,
    "-B", out_dir,
    "-DCMAKE_EXPORT_COMPILE_COMMANDS=ON",
    "-DCMAKE_BUILD_TYPE=Debug",
  }, { text = true }, vim.schedule_wrap(function(result)
    if uv.fs_stat(out_dir .. "/compile_commands.json") then
      vim.notify("clangd: compile_commands.json ready, restarting clangd", vim.log.levels.INFO)
      for _, client in ipairs(vim.lsp.get_clients { name = "clangd" }) do
        if client.config.root_dir == root_dir then
          client:stop()
        end
      end
      -- Re-enabling re-attaches clangd to the open C/C++ buffers with the new cmd.
      vim.defer_fn(function()
        vim.lsp.enable("clangd", false)
        vim.lsp.enable "clangd"
      end, 500)
    else
      local tail = vim.list_slice(vim.split(result.stderr or "", "\n", { trimempty = true }), -8)
      vim.notify(
        ("clangd: cmake configure failed (exit %d) in %s\n%s"):format(result.code, source_dir, table.concat(tail, "\n")),
        vim.log.levels.WARN
      )
    end
  end))
end

local function make_cmd(root_dir)
  local cmd = vim.deepcopy(base_cmd)
  local cc_dir = root_dir and find_compile_commands_dir(root_dir)
  if cc_dir then
    table.insert(cmd, "--compile-commands-dir=" .. remap_compile_commands(cc_dir, root_dir))
  elseif root_dir then
    -- Defer so the notification/system call happens after the client has started.
    vim.schedule(function()
      generate_compile_commands(root_dir)
    end)
  end
  return cmd
end

return {
  cmd = function(dispatchers, config)
    local root = (config and config.root_dir) or find_root(uv.cwd())
    return vim.lsp.rpc.start(make_cmd(root), dispatchers)
  end,
  init_options = {
    clangdFileStatus = true,
  },
  root_dir = function(bufnr, on_dir)
    local fname = vim.api.nvim_buf_get_name(bufnr)
    on_dir(find_root(fname) or (fname ~= "" and vim.fs.dirname(fname)) or uv.cwd())
  end,
  capabilities = {
    offsetEncoding = { "utf-16" },
  },
}
