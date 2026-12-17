vim.pack.add({
  { src = "https://github.com/mrcjkb/rustaceanvim", version = vim.version.range("9") },
  { src = "https://github.com/saecki/crates.nvim", version = "stable" },
})

local terminal = require("plugins.terminal")
local dap = require("dap")

-- Run in the bottom terminal (<M-t>), like <leader>r, instead of a new split
-- for every run.
local in_terminal = {
  execute_command = function(command, args, cwd, opts)
    local words = {}
    for name, value in pairs(opts and opts.env or {}) do
      table.insert(words, name .. "=" .. vim.fn.shellescape(value))
    end
    table.insert(words, command)
    for _, arg in ipairs(args) do
      -- test names with spaces or brackets ("src/lib.rs - add (line 3)")
      table.insert(words, arg:match("^[%w_%-=:/.,+@]+$") and arg or vim.fn.shellescape(arg))
    end
    terminal.run(cwd or vim.fn.getcwd(), table.concat(words, " "))
  end,
}

vim.g.rustaceanvim = {
  tools = {
    executor = in_terminal,
    -- A test goes to the test explorer (tests.lua): ✓ / ✗ next to it, the
    -- panic message at the line that failed. `cargo test` for the whole
    -- crate still runs in the terminal.
    test_executor = "neotest",
    crate_test_executor = in_terminal,
  },
  -- <F5> asks rust-analyzer what can be debugged at that moment, instead of
  -- building every binary and test in the background when a file opens
  dap = { autoload_configurations = false },
}

local function rust_lsp(...)
  local args = { ... }
  return function()
    vim.cmd.RustLsp(args)
  end
end

-- Started by rustaceanvim, not by vim.lsp.enable() in lsp.lua. It also adds
-- :RustLsp, which the keys below use.
vim.lsp.config("rust-analyzer", {
  settings = {
    ["rust-analyzer"] = {
      check = { command = "clippy" },
      -- Clippy on save builds in target/rust-analyzer, not target/. Without
      -- this a `cargo run` right after saving sits at "Blocking waiting for
      -- file lock" until clippy is done.
      cargo = { targetDir = true },
      -- nightly rustfmt so rustfmt.toml can use unstable options (brace_style, ...)
      rustfmt = { extraArgs = { "+nightly" } },
    },
  },
  on_attach = function(_, bufnr)
    local function map(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = bufnr, desc = "Rust: " .. desc })
    end

    -- "▶ Run | Debug" above main and every test; `grx` on that line does it
    vim.lsp.codelens.enable(true, { bufnr = bufnr })

    map("<leader>t", rust_lsp("run"), "run the test (or main) under the cursor")
    map("<leader>T", rust_lsp("testables"), "pick a test to run")
    map("<leader>R", rust_lsp("runnables"), "pick what to run: a binary, example, test or bench")
    map("<leader>dd", rust_lsp("debug"), "debug the test (or main) under the cursor")
    for _, lhs in ipairs({ "<F5>", "<leader>dc" }) do
      map(lhs, function()
        if dap.session() then
          dap.continue()
        else
          vim.cmd.RustLsp("debuggables")
        end
      end, "debug: pick what to start / continue")
    end

    map("K", rust_lsp("hover", "actions"), "docs, with actions (K again to go into them)")
    map("gra", rust_lsp("codeAction"), "code action / quick fix")
    map("<leader>ce", rust_lsp("renderDiagnostic", "current"), "the compiler's full error for this line")
    map("<leader>cE", rust_lsp("explainError", "current"), "explain the error code on this line")
    map("<leader>cm", rust_lsp("expandMacro"), "expand the macro under the cursor")
    map("<leader>cc", rust_lsp("openCargo"), "open Cargo.toml")
    map("<leader>cp", rust_lsp("parentModule"), "go to the parent module")
    map("<leader>co", rust_lsp("openDocs"), "open docs.rs for the symbol under the cursor")
    -- A whole fn / struct / impl / match arm / field past its neighbour, where
    -- <M-Up> / <M-Down> move a single line
    map("<M-S-Up>", rust_lsp("moveItem", "up"), "move the item under the cursor up")
    map("<M-S-Down>", rust_lsp("moveItem", "down"), "move the item under the cursor down")
  end,
})

-- Cargo.toml: the newest version next to each dependency, completion of crate
-- names, versions and features, `K` for crate info, `gra` to upgrade.
require("crates").setup({
  lsp = { enabled = true, actions = true, completion = true, hover = true },
})
