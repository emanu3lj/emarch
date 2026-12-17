local map = vim.keymap.set

map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
map("n", "<leader>h", "<cmd>edit " .. vim.fn.stdpath("config") .. "/README.md<CR>", { desc = "Cheat sheet" })
vim.api.nvim_create_user_command("RustHelp", "edit " .. vim.fn.stdpath("config") .. "/rust/doc.md", { desc = "Rust commands" })
vim.api.nvim_create_user_command("PythonHelp", "edit " .. vim.fn.stdpath("config") .. "/python/doc.md", { desc = "Python keys" })

map("n", "<M-j>", "<cmd>cnext<CR>", { desc = "Quickfix next" })
map("n", "<M-k>", "<cmd>cprev<CR>", { desc = "Quickfix prev" })

map("n", "<M-Down>", "<cmd>m .+1<CR>==", { desc = "Move line down" })
map("n", "<M-Up>", "<cmd>m .-2<CR>==", { desc = "Move line up" })
map("v", "<M-j>", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "<M-k>", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

map("n", "<leader>cd", ":lcd %:p:h<CR>", { desc = "Change local dir to file path" })
map("n", "tn", ":tabnew<CR>", { desc = "New tab" })
map("n", "tq", ":tabclose<CR>", { desc = "Close tab" })
