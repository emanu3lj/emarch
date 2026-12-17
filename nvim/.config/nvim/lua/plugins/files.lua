vim.pack.add({ "https://github.com/nvim-mini/mini.files" })

local files = require("mini.files")
files.setup({ mappings = { go_in_plus = "<CR>" }, windows = { preview = true } })

vim.keymap.set("n", "-", function()
  if files.close() then
    return
  end
  local path = vim.api.nvim_buf_get_name(0)
  files.open(vim.uv.fs_stat(path) and path or nil)
  files.reveal_cwd()
end, { desc = "Open / close files" })
