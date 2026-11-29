vim.pack.add({
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/nvim-telescope/telescope.nvim",
})

local map = vim.keymap.set
map("n", "<leader>sf", "<cmd>Telescope find_files<CR>", { desc = "Files" })
map("n", "<leader>sg", "<cmd>Telescope live_grep<CR>", { desc = "Grep" })
map("n", "<leader>sb", "<cmd>Telescope buffers<CR>", { desc = "Buffers" })
map("n", "<leader>sd", "<cmd>Telescope diagnostics<CR>", { desc = "Diagnostics" })
map("n", "<leader>ss", "<cmd>Telescope lsp_document_symbols<CR>", { desc = "Symbols" })
