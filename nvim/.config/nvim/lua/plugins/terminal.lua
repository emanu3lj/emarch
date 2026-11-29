local term_buf

local function toggle_terminal()
  local win = term_buf and vim.fn.bufwinid(term_buf) or -1
  if win ~= -1 then
    pcall(vim.api.nvim_win_hide, win)
    return
  end
  vim.cmd("botright 12split")
  if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
    vim.api.nvim_win_set_buf(0, term_buf)
  else
    vim.cmd.terminal()
    term_buf = vim.api.nvim_get_current_buf()
  end
  vim.cmd.startinsert()
end

vim.api.nvim_create_autocmd("TermOpen", {
  callback = function()
    vim.cmd("setlocal nonumber norelativenumber signcolumn=no")
  end,
})

vim.keymap.set({ "n", "t" }, "<M-t>", toggle_terminal, { desc = "Toggle terminal" })
