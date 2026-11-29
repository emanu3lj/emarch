vim.pack.add({
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/mason-org/mason.nvim",
})

require("mason").setup()

vim.lsp.config("lua_ls", {
  settings = { Lua = { runtime = { version = "LuaJIT" }, workspace = { library = { vim.env.VIMRUNTIME } } } },
})
vim.lsp.config("rust_analyzer", { settings = { ["rust-analyzer"] = { check = { command = "clippy" } } } })
vim.lsp.config("gopls", { settings = { gopls = { staticcheck = true } } })
vim.lsp.config("yamlls", {
  settings = { yaml = { schemas = { kubernetes = { "k8s/**/*.yaml", "kubernetes/**/*.yaml", "*.k8s.yaml" } } } },
})
vim.lsp.config("htmx", { filetypes = { "html" } })
vim.lsp.enable({
  "lua_ls",
  "rust_analyzer",
  "gopls",
  "clangd",
  "marksman",
  "jsonls",
  "yamlls",
  "html",
  "htmx",
  "cssls",
})
vim.lsp.inlay_hint.enable()
vim.diagnostic.config({ virtual_text = true })

vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
