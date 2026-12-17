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
map("n", "<leader>sw", "<cmd>Telescope lsp_dynamic_workspace_symbols<CR>", { desc = "Symbols in the project" })
map("n", "<leader>sr", "<cmd>Telescope lsp_references<CR>", { desc = "References, with preview" })
map("n", "<leader>si", "<cmd>Telescope lsp_incoming_calls<CR>", { desc = "Who calls this" })
map("n", "<leader>so", "<cmd>Telescope lsp_outgoing_calls<CR>", { desc = "What this calls" })
