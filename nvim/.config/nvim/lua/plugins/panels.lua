-- IDE panels (trouble.nvim). They update as you type and save.
--
--   <leader>e  Problems, at the bottom: every error and warning in the
--              project, by file. Clippy checks the whole project on save, so
--              this includes files you don't have open.
--   <leader>o  Outline, on the right: the structs, enums, traits, impls and
--              functions of this file. It follows the cursor.
--
-- In both: <CR> jumps there, q closes, ? lists the keys.
-- The main branch: the last release (3.7.1) uses an LSP call Neovim 0.12
-- warns about ("client.request is deprecated") every time the Outline opens
vim.pack.add({ "https://github.com/folke/trouble.nvim" })

require("trouble").setup()

local map = vim.keymap.set
map("n", "<leader>e", "<cmd>Trouble diagnostics toggle focus=true<CR>", { desc = "Problems panel: project errors" })
map("n", "<leader>o", "<cmd>Trouble symbols toggle<CR>", { desc = "Outline panel: this file's structure" })
