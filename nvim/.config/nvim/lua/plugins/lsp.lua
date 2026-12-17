vim.pack.add({
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/mason-org/mason.nvim",
})

require("mason").setup()

vim.lsp.config("lua_ls", {
  settings = { Lua = { runtime = { version = "LuaJIT" }, workspace = { library = { vim.env.VIMRUNTIME } } } },
})
vim.lsp.config("gopls", { settings = { gopls = { staticcheck = true } } })
vim.lsp.config("yamlls", {
  settings = { yaml = { schemas = { kubernetes = { "k8s/**/*.yaml", "kubernetes/**/*.yaml", "*.k8s.yaml" } } } },
})
vim.lsp.config("htmx", { filetypes = { "html" } })
-- taplo: checks Cargo.toml as you type, completes its keys
-- ([profile.release], edition, ...), K explains them.
-- crates.nvim (rust.lua) adds the dependency versions. No format on save:
-- taplo would join arrays you spread over several lines.
vim.lsp.config("taplo", {
  -- Outside a git repo taplo has no project folder and ignores the file:
  -- the file's own folder will do
  root_dir = function(bufnr, on_dir)
    on_dir(
      vim.fs.root(bufnr, { ".taplo.toml", "taplo.toml", ".git" }) or vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
    )
  end,
  -- What a valid Cargo.toml looks like, from SchemaStore. Named here, because
  -- taplo 0.10 can't read SchemaStore's list of schemas any more.
  settings = {
    evenBetterToml = {
      schema = {
        enabled = true,
        associations = { [".*/Cargo\\.toml$"] = "https://www.schemastore.org/cargo.json" },
      },
    },
  },
  on_init = function(client)
    client.server_capabilities.documentFormattingProvider = false
    client.server_capabilities.documentRangeFormattingProvider = false
  end,
})
-- Rust and Python are not in this list: plugins/rust.lua starts rust-analyzer,
-- plugins/python.lua starts ty and ruff
vim.lsp.enable({
  "lua_ls",
  "gopls",
  "clangd",
  "marksman",
  "jsonls",
  "yamlls",
  "html",
  "htmx",
  "cssls",
  "roslyn_ls",
  "taplo",
})
vim.lsp.inlay_hint.enable()
-- Messages at the end of the line; one too long for the window wraps below it
require("plugins.diagnostic_wrap").setup()

-- When the cursor rests on a name, every use of it in the file lights up:
-- yellow where it's read, orange where it's written. On `fn` or `return` it
-- shows every exit point of the function; on `?` every early return.
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if not (client and client:supports_method("textDocument/documentHighlight", ev.buf)) then
      return
    end
    local group = vim.api.nvim_create_augroup("lsp_highlight_" .. ev.buf, { clear = true })
    vim.api.nvim_create_autocmd("CursorHold", {
      group = group,
      buffer = ev.buf,
      callback = function()
        -- the server may have stopped in the meantime
        if #vim.lsp.get_clients({ bufnr = ev.buf, method = "textDocument/documentHighlight" }) > 0 then
          vim.lsp.buf.document_highlight()
        end
      end,
    })
    vim.api.nvim_create_autocmd({ "CursorMoved", "InsertEnter", "BufLeave" }, {
      group = group,
      buffer = ev.buf,
      callback = function()
        vim.lsp.buf.clear_references()
      end,
    })
  end,
})

vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
vim.keymap.set("n", "<leader>ch", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = "Show / hide inlay hints (the grey types)" })
