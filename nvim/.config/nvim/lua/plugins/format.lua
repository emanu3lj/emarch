vim.pack.add({ "https://github.com/stevearc/conform.nvim" })

require("conform").setup({
  formatters_by_ft = {
    lua = { "stylua" },
    go = { "goimports" },
    json = { "prettierd" },
    yaml = { "prettierd" },
    markdown = { "prettierd" },
    html = { "prettierd" },
    css = { "prettierd" },
    cs = { "csharpier" },
    -- sorts the imports, then formats. It doesn't delete unused imports,
    -- that would eat one you just typed: <leader>cf does it when you ask
    python = { "ruff_organize_imports", "ruff_format" },
  },
  format_on_save = { timeout_ms = 1000, lsp_format = "fallback" },
})
