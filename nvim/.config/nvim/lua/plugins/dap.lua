vim.pack.add({
  "https://github.com/mfussenegger/nvim-dap",
  "https://github.com/igorlfs/nvim-dap-view",
})

local dap = require("dap")

-- Panel with variables, watches, breakpoints and call stack, plus a window
-- with the program's output. Opens when debugging starts; when it ends the
-- panel closes and the output stays.
require("dap-view").setup({
  winbar = { default_section = "scopes" },
  virtual_text = { enabled = true },
  auto_toggle = "keep_terminal",
})

-- Show Dictionary/List/HashSet/... as items instead of their internals (like Rider)
require("plugins.dap_collections").setup()

vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn" })
vim.fn.sign_define("DapStopped", { text = "→", texthl = "DiagnosticOk", linehl = "Visual" })

-- C#: netcoredbg from Mason
dap.adapters.coreclr = {
  type = "executable",
  command = "netcoredbg",
  args = { "--interpreter=vscode" },
}

-- netcoredbg can't start the program in a real terminal, it only reports what
-- the program printed. Feed that into a terminal buffer and hand it to the
-- session, so dap-view shows it as the output window (cleared on every run).
-- Output only: Console.ReadLine gets no input under netcoredbg.
local out_buf, out_chan

local function out_send(text)
  pcall(vim.api.nvim_chan_send, out_chan, text)
end

dap.listeners.on_session["cs-output"] = function(_, new)
  if not (new and new.config and new.config.type == "coreclr") or new.term_buf then
    return
  end
  if not (out_buf and vim.api.nvim_buf_is_valid(out_buf)) then
    out_buf = vim.api.nvim_create_buf(false, true)
    out_chan = vim.api.nvim_open_term(out_buf, {})
  end
  out_send("\27[H\27[2J\27[3J")
  new.term_buf = out_buf
end

dap.defaults.coreclr.on_output = function(_, event)
  if event.category == "stdout" or event.category == "stderr" then
    out_send((event.output:gsub("\r?\n", "\r\n")))
  elseif event.category ~= "telemetry" then
    require("dap.repl").append(event.output, "$", { newline = false })
  end
end

local function csproj_dir()
  return vim.fs.root(0, function(name)
    return name:match("%.csproj$") ~= nil
  end)
end

-- Builds the project the current file belongs to and returns its .dll
local function build_dll()
  local dir = csproj_dir()
  if not dir then
    vim.notify("No .csproj above this file", vim.log.levels.ERROR)
    return dap.ABORT
  end
  vim.notify("dotnet build ...")
  vim.cmd.redraw()
  local res = vim.system({ "dotnet", "build", dir }, { text = true }):wait()
  if res.code ~= 0 then
    local errors = vim.tbl_filter(function(line)
      return line:match(": error ") ~= nil
    end, vim.split(res.stdout, "\n"))
    vim.notify("Build failed:\n" .. table.concat(errors, "\n"), vim.log.levels.ERROR)
    return dap.ABORT
  end
  local csproj = vim.fs.find(function(name)
    return name:match("%.csproj$") ~= nil
  end, { path = dir, limit = 1 })[1]
  local name = vim.fn.fnamemodify(csproj, ":t:r") .. ".dll"
  return vim.fs.find(name, { path = dir .. "/bin/Debug", limit = 1 })[1]
end

dap.configurations.cs = {
  {
    type = "coreclr",
    name = "Build and debug",
    request = "launch",
    program = build_dll,
    -- Same folder `dotnet run` uses, so relative paths like "input.txt" work
    cwd = csproj_dir,
  },
}

local map = vim.keymap.set
map("n", "<F5>", dap.continue, { desc = "Debug: start / continue" })
map("n", "<F10>", dap.step_over, { desc = "Debug: step over" })
map("n", "<F11>", dap.step_into, { desc = "Debug: step into" })
map("n", "<S-F11>", dap.step_out, { desc = "Debug: step out" })
map("n", "<leader>dc", dap.continue, { desc = "Debug: start / continue" })
map("n", "<leader>dn", dap.step_over, { desc = "Debug: step over" })
map("n", "<leader>di", dap.step_into, { desc = "Debug: step into" })
map("n", "<leader>do", dap.step_out, { desc = "Debug: step out" })
map("n", "<leader>db", dap.toggle_breakpoint, { desc = "Debug: toggle breakpoint" })
map("n", "<leader>dB", function()
  dap.set_breakpoint(vim.fn.input("Stop when: "))
end, { desc = "Debug: conditional breakpoint" })
map("n", "<leader>dq", dap.terminate, { desc = "Debug: stop" })
map("n", "<leader>dv", function()
  if out_buf and vim.fn.bufwinid(out_buf) ~= -1 then
    require("dap-view").close(true) -- panel and output window
  else
    require("dap-view").toggle()
  end
end, { desc = "Debug: show / hide panel and output" })
-- Watches stay for the whole nvim session and are re-evaluated on every stop,
-- so a `}`, `==` or `if` picked up under the cursor would error on each run.
local NOT_A_VALUE = {}
for word in
  (
    "if else for foreach while do switch case default break continue return var new using "
    .. "int long double bool char string void class struct static public private in is as "
    .. "def elif pass import from with try except finally raise lambda not and or assert del "
    .. "let mut fn match impl pub enum mod use loop move ref where trait type const crate super dyn unsafe async await"
  ):gmatch("%S+")
do
  NOT_A_VALUE[word] = true
end
map("n", "<leader>dw", function()
  local expr = vim.fn.expand("<cexpr>")
  if not expr:match("^[%a_]") or NOT_A_VALUE[expr] then
    vim.notify("Nothing to watch under the cursor: " .. expr, vim.log.levels.WARN)
    return
  end
  require("dap-view").add_expr(expr)
end, { desc = "Debug: watch word under cursor" })
map("n", "<leader>dr", function()
  require("dap-view").open()
  require("dap-view").jump_to_view("repl")
  vim.cmd.startinsert()
end, { desc = "Debug: REPL, type code to evaluate" })
