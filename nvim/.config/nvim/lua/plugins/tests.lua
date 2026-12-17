-- Test explorer (neotest), for Rust. rust-analyzer finds the tests: the same
-- ones the "▶ Run Test" lines above them show.
--
--   ✓ / ✗ next to each test once it ran
--   a failing test: its output pops up, and the panic message shows as an
--   error at the line that panicked (]d, <leader>e), also in the quickfix
--   list (<M-j> / <M-k>)
--   <leader>u: every test of the project as a tree on the right, to run,
--   debug or watch any of them, and read what it printed
--
-- <leader>t, <leader>T and "▶ Run Test" all run through here (rust.lua).
-- Loaded after rust.lua: the adapter reads rustaceanvim's settings.
vim.pack.add({
  "https://github.com/nvim-neotest/nvim-nio",
  { src = "https://github.com/nvim-neotest/neotest", version = vim.version.range("5") },
})

local neotest = require("neotest")

neotest.setup({
  adapters = { require("rustaceanvim.neotest") },
})

vim.keymap.set("n", "<leader>u", function()
  neotest.summary.toggle()
end, { desc = "Tests panel: run / debug / watch tests, see their output" })
