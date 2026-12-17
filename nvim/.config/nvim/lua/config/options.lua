vim.g.mapleader = " "

vim.o.number = true
vim.o.relativenumber = true
vim.o.signcolumn = "yes"
vim.o.scrolloff = 8
vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.o.expandtab = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.clipboard = "unnamedplus"
vim.o.undofile = true
vim.o.swapfile = false
-- How long the cursor rests before the name under it lights up everywhere
-- (lsp.lua). The default, 4 seconds, feels like never.
vim.o.updatetime = 250

-- Folds follow the code: zc closes the fn / impl / block under the cursor,
-- zo opens it, za toggles, zM closes all, zR opens all. Files open unfolded.
vim.o.foldmethod = "expr"
vim.o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.o.foldlevelstart = 99
vim.o.foldtext = "" -- a closed fold shows its first line, in color
