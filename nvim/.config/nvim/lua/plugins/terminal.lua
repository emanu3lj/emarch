local term_buf

local function toggle_terminal()
  local win = term_buf and vim.fn.bufwinid(term_buf) or -1
  if win ~= -1 then
    if not pcall(vim.api.nvim_win_hide, win) then
      -- It's the last window and can't be hidden: show the previous file in it instead
      vim.cmd(vim.fn.bufnr("#") > 0 and "buffer #" or "enew")
    end
    return
  end
  vim.cmd("botright 12split")
  if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
    vim.api.nvim_win_set_buf(0, term_buf)
  else
    vim.cmd.terminal()
    term_buf = vim.api.nvim_get_current_buf()
    -- Close it whenever the shell exits. nvim alone only does that
    -- when the last command succeeded, leaving "[Process exited 1]" behind
    vim.api.nvim_create_autocmd("TermClose", {
      buffer = term_buf,
      nested = true,
      callback = function(ev)
        if vim.api.nvim_buf_is_valid(ev.buf) then
          vim.api.nvim_buf_delete(ev.buf, { force = true })
        end
      end,
    })
  end
  vim.cmd.startinsert()
end

-- Saves everything, then types the command into the bottom terminal, in `dir`
local function run(dir, command)
  vim.cmd("silent! wall")
  local win = term_buf and vim.fn.bufwinid(term_buf) or -1
  if win ~= -1 then
    vim.api.nvim_set_current_win(win)
    vim.cmd.startinsert()
  else
    toggle_terminal()
  end
  vim.fn.chansend(vim.bo[term_buf].channel, "cd " .. vim.fn.shellescape(dir) .. " && " .. command .. "\r")
end

-- Builds and runs the project the file belongs to, from the project folder
-- (so relative paths like "input.txt" work)
local PROJECTS = {
  { file = "%.csproj$", command = "dotnet run" },
  { file = "^Cargo%.toml$", command = "cargo run" },
}

local function run_project()
  for _, project in ipairs(PROJECTS) do
    local dir = vim.fs.root(0, function(name)
      return name:match(project.file) ~= nil
    end)
    if dir then
      return run(dir, project.command)
    end
  end
  vim.notify("No .csproj or Cargo.toml above this file", vim.log.levels.ERROR)
end

vim.api.nvim_create_autocmd("TermOpen", {
  callback = function()
    vim.cmd("setlocal nonumber norelativenumber signcolumn=no")
  end,
})

-- Coming back to the terminal window puts you straight into typing mode
vim.api.nvim_create_autocmd({ "WinEnter", "BufEnter" }, {
  callback = function()
    if vim.bo.buftype == "terminal" then
      vim.cmd.startinsert()
    end
  end,
})

-- <C-h/j/k/l> jump between windows, also straight out of the terminal
for key, where in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  vim.keymap.set({ "n", "t" }, "<C-" .. key .. ">", "<Cmd>wincmd " .. key .. "<CR>", { desc = "Window " .. where })
end

vim.keymap.set({ "n", "t" }, "<M-t>", toggle_terminal, { desc = "Toggle terminal" })
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Leave terminal typing mode" })
vim.keymap.set("n", "<leader>r", run_project, { desc = "Build and run the project (dotnet / cargo)" })

return { run = run }
