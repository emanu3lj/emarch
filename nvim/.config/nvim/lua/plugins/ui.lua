vim.pack.add({
  "https://github.com/ellisonleao/gruvbox.nvim",
  "https://github.com/brenoprata10/nvim-highlight-colors",
  "https://github.com/nvim-tree/nvim-web-devicons",
})

vim.cmd.colorscheme("gruvbox")
require("nvim-highlight-colors").setup({})
