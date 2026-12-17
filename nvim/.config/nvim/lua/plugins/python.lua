local terminal = require("plugins.terminal")

-- A project is the nearest folder above the file that holds one of these
local PROJECT = { "pyproject.toml", "uv.lock", "setup.py", "requirements.txt", ".venv", "venv", ".git" }

local function project_dir()
  return vim.fs.root(0, PROJECT) or vim.fn.expand("%:p:h")
end

-- The project's virtual environment: the activated one, else .venv/ or venv/
-- in the project or in a folder above it. The language server, <leader>r and
-- the tests all take their interpreter from here, so what is checked is what
-- runs.
local function venv(dir)
  if vim.env.VIRTUAL_ENV then
    return vim.env.VIRTUAL_ENV
  end
  return vim.fs.find(function(name, path)
    return (name == ".venv" or name == "venv") and vim.uv.fs_stat(path .. "/" .. name .. "/bin/python") ~= nil
  end, { path = dir, upward = true })[1]
end

local function python(dir)
  local env = venv(dir)
  return env and env .. "/bin/python" or "python3"
end

-- A path as typed into the terminal: relative to the project, quoted if needed
local function arg(dir, path)
  path = vim.fs.relpath(dir, path) or path
  return path:match("^[%w_%-=:/.,+@]+$") and path or vim.fn.shellescape(path)
end

-- "tests/test_cart.py::TestCart::test_total" for the test under the cursor:
-- the file, the classes around the cursor, then the test function. Outside a
-- test it is the class or just the file, and pytest runs all of that.
local function test_under_cursor(dir)
  local node = vim.treesitter.get_node()
  -- On a decorator line (@pytest.mark...) the cursor is beside the function
  local decorator = node
  while decorator and decorator:type() ~= "decorator" do
    decorator = decorator:parent()
  end
  if decorator then
    node = decorator:parent():field("definition")[1]
  end

  local names = {}
  while node do
    local kind = node:type()
    if kind == "class_definition" or kind == "function_definition" then
      local name = vim.treesitter.get_node_text(node:field("name")[1], 0)
      if kind == "class_definition" then
        table.insert(names, 1, name)
      else
        -- a function inside a test is not a test: start over from this one
        names = name:match("^test") and { name } or {}
      end
    end
    node = node:parent()
  end
  table.insert(names, 1, vim.fs.relpath(dir, vim.api.nvim_buf_get_name(0)) or vim.api.nvim_buf_get_name(0))
  return table.concat(names, "::")
end

local function run_file()
  local dir = project_dir()
  terminal.run(dir, arg(dir, python(dir)) .. " " .. arg(dir, vim.api.nvim_buf_get_name(0)))
end

local function run_tests(under_cursor)
  local dir = project_dir()
  local what = under_cursor and " " .. arg(dir, test_under_cursor(dir)) or ""
  terminal.run(dir, arg(dir, python(dir)) .. " -m pytest" .. what)
end

-- Everything that can be wrong with the project, in one go: lint, types, tests
local function check_project()
  local dir = project_dir()
  local env = venv(dir)
  terminal.run(
    dir,
    table.concat({
      "ruff check",
      "ty check" .. (env and " --python " .. arg(dir, env) or ""),
      arg(dir, python(dir)) .. " -m pytest -q",
    }, "; ")
  )
end

-- ty: types, docs, go to definition, references, rename, auto-import.
vim.lsp.config("ty", {
  settings = {
    ty = {
      -- Check every file in the project, not only the open ones: after an
      -- edit, <leader>sd lists what it broke anywhere
      diagnosticMode = "workspace",
    },
  },
  before_init = function(_, config)
    -- ty finds <project>/.venv on its own. This also covers venv/ and an
    -- environment in a folder above the project.
    local env = venv(config.root_dir or vim.fn.getcwd())
    if env then
      config.settings.ty.configuration = { environment = { python = env } }
    end
  end,
  -- Tell ty when files change on disk, which Neovim leaves off on Linux. ty
  -- then re-checks on every save and asks Neovim to fetch the result again.
  capabilities = { workspace = { didChangeWatchedFiles = { dynamicRegistration = true } } },
  handlers = {
    -- ty only offers diagnostics a moment after it starts, once it has read
    -- the settings above. That is the first time the whole project can be asked for.
    ["client/registerCapability"] = function(err, params, ctx)
      local result = vim.lsp.handlers["client/registerCapability"](err, params, ctx)
      vim.lsp.buf.workspace_diagnostics({ client_id = ctx.client_id })
      return result
    end,
    -- "Fetch again", after a save: Neovim asks for the files that are closed
    -- but skips the open ones, so a caller you have open in another window
    -- would keep its old errors. `_refresh` is internal to Neovim, hence pcall.
    ["workspace/diagnostic/refresh"] = function(err, result, ctx)
      local client = vim.lsp.get_client_by_id(ctx.client_id)
      for buf in pairs(client and client.attached_buffers or {}) do
        pcall(vim.lsp.diagnostic._refresh, buf, ctx.client_id)
      end
      return vim.lsp.handlers["workspace/diagnostic/refresh"](err, result, ctx)
    end,
  },
})

-- ruff: lint warnings and their quick fixes (`gra`). Formatting is in format.lua.
vim.lsp.config("ruff", {
  -- ty already reports syntax errors, this would show each one twice
  init_options = { settings = { showSyntaxErrors = false } },
})

vim.lsp.enable({ "ty", "ruff" })

vim.api.nvim_create_autocmd("FileType", {
  pattern = "python",
  callback = function(ev)
    local function map(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = "Python: " .. desc })
    end

    map("<leader>r", run_file, "run this file")
    map("<leader>t", function()
      run_tests(true)
    end, "run the test under the cursor (or the class / file)")
    map("<leader>T", function()
      run_tests(false)
    end, "run every test in the project")
    map("<leader>cv", check_project, "verify the project: lint, types and tests")
    map("<leader>cf", function()
      vim.lsp.buf.code_action({ context = { only = { "source.fixAll.ruff" }, diagnostics = {} }, apply = true })
    end, "fix everything ruff can fix safely")
  end,
})
