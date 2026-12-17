vim.pack.add({ "https://github.com/nvim-treesitter/nvim-treesitter" })

require("nvim-treesitter").install({
  "rust",
  "go",
  "gomod",
  "gosum",
  "gowork",
  "c_sharp",
  "python",
  "json",
  "yaml",
  "toml",
  "html",
  "css",
  "javascript",
  "bash",
  "zsh",
  "make",
  "dockerfile",
  "git_config",
  "gitcommit",
  "gitignore",
  "git_rebase",
  "diff",
  "comment",
})

vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    pcall(vim.treesitter.start, args.buf)
  end,
})
