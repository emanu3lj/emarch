vim.pack.add({ "https://github.com/lewis6991/gitsigns.nvim" })

require("gitsigns").setup()

local map = vim.keymap.set
map("n", "]h", "<cmd>Gitsigns nav_hunk next<CR>", { desc = "Next git change" })
map("n", "[h", "<cmd>Gitsigns nav_hunk prev<CR>", { desc = "Previous git change" })
map("n", "<leader>gp", "<cmd>Gitsigns preview_hunk<CR>", { desc = "Preview git change" })
map("n", "<leader>gb", "<cmd>Gitsigns blame_line<CR>", { desc = "Blame line" })
