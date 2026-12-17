# Neovim cheat sheet

Leader is `Space`. Forgot a key? `<leader>fk` lists your own keys first (`mine`),
then Vim's built-in ones (`vim`). `<CR>` runs one of yours, or opens the help
page for a Vim key.

## Files (mini.files)

`-` opens columns from your working folder down to the current file, with a
preview on the right. Edit them like text, `=` applies (`y` to confirm).

| Key           | Action                                     |
| ------------- | ------------------------------------------ |
| `-` / `q`     | Open / close                               |
| `<CR>`        | Into folder / open file and close          |
| `l` / `h`     | Into folder or open file / up a folder     |
| `@`           | Jump back to the working folder            |
| `g?`          | All keys                                   |
| type a name   | New file (end with `/` for a folder)       |
| `dd`          | Delete                                     |
| edit the name | Rename                                     |
| `dd` then `p` | Move (paste it in another folder's column) |
| `=`           | Apply changes                              |

## File tree (nvim-tree)

A sidebar on the left, like VS Code's Explorer. One click opens a folder or
file. It follows the file you're editing and marks git changes. `nvim .`
opens it too.

| Key            | Action                                 |
| -------------- | -------------------------------------- |
| `<C-b>`        | Show / hide (`<C-u>` still scrolls up) |
| click / `<CR>` | Open / close folder, open file         |
| `a`            | New file (end with `/` for a folder)   |
| `r` / `d`      | Rename / delete                        |
| `x` `c` / `p`  | Cut, copy / paste                      |
| `H`            | Show / hide dotfiles                   |
| `g?`           | All keys                               |

## Search

| Key          | Action          |
| ------------ | --------------- |
| `<leader>sf` | Files           |
| `<leader>sg` | Grep            |
| `<leader>sb` | Open buffers    |
| `<leader>sd` | Diagnostics     |
| `<leader>ss` | Symbols in file |
| `<leader>fk` | All keys        |

## Panels

They stay open and update as you type and save.

| Key         | Action                                                   |
| ----------- | -------------------------------------------------------- |
| `<leader>e` | Problems: every error and warning in the project, bottom |
| `<leader>o` | Outline: structs, functions, impls of this file, right   |
| `<leader>u` | Tests (Rust): run, debug, watch, output, right           |

In Problems and Outline `<CR>` jumps, `q` closes, `?` lists the keys.

## Code

Formatting runs on save. Linting comes from the language servers.

| Key         | Action                     |
| ----------- | -------------------------- |
| `gd`        | Go to definition           |
| `K`         | Docs                       |
| `grr`       | References                 |
| `grn`       | Rename                     |
| `gra`       | Code action / quick fix    |
| `gri`       | Implementation             |
| `gO`        | Symbols outline            |
| `]d` / `[d` | Next / previous diagnostic |
| `<C-w>d`    | Diagnostic under cursor    |

When the cursor rests on a name, every use of it in the file lights up.

| Key                  | Action                                               |
| -------------------- | ---------------------------------------------------- |
| `an` / `in` (visual) | Grow / shrink the selection: expression, block, fn   |
| `za`                 | Fold / unfold the fn, impl or block under the cursor |
| `zM` / `zR`          | Fold everything / unfold everything                  |
| `<leader>ch`         | Show / hide inlay hints (the grey types)             |

## Quickfix and tabs

`grr` (references) fills the quickfix list. In Telescope, `<C-q>` sends the
results there.

| Key               | Action                                    |
| ----------------- | ----------------------------------------- |
| `<M-j>` / `<M-k>` | Next / previous quickfix item             |
| `tn`              | New tab                                   |
| `tq`              | Close tab                                 |
| `gt` / `gT`       | Next / previous tab                       |
| `<leader>cd`      | Use the file's folder as working dir here |

## Moving lines

| Key                             | Action                            |
| ------------------------------- | --------------------------------- |
| `<M-Down>` / `<M-Up>`           | Move the current line down / up   |
| `<M-j>` / `<M-k>` (visual mode) | Move the selected lines down / up |

## Terminal

| Key           | Action                                       |
| ------------- | -------------------------------------------- |
| `<M-t>`       | Open / hide the terminal at the bottom       |
| `<C-k>`       | Jump up to the code, straight from the shell |
| `<C-j>`       | Jump back down, already typing               |
| `<C-h>/<C-l>` | Window left / right (works everywhere)       |
| `<Esc><Esc>`  | Stop typing in it (to scroll or copy)        |

Hiding keeps the shell running. `exit` (or `<C-d>`) closes it for good,
even after a failed command.
In the shell, `<C-l>` no longer clears: type `clear`.

## Completion

| Key               | Action               |
| ----------------- | -------------------- |
| `<C-n>` / `<C-p>` | Next / previous item |
| `<C-y>`           | Accept               |
| `<C-e>`           | Close                |
| `<C-space>`       | Open menu / docs     |
| `<Tab>`           | Next snippet field   |

Brackets and quotes close themselves: `(` adds `)` unless a word follows it,
typing `)` steps over the one that's there, `<BS>` in `()` deletes both,
`<CR>` in `{}` opens the block. In Rust `'` stays single (lifetimes).

## Git

| Key          | Action                 |
| ------------ | ---------------------- |
| `]h` / `[h`  | Next / previous change |
| `<leader>gp` | Preview change         |
| `<leader>gb` | Blame line             |

## Rust

`:RustHelp` lists the Rust keys and commands: running, the test panel,
debugging, Cargo.toml, cargo, errors in the quickfix list.

## C#

The Roslyn language server starts when you open a `.cs` file that has a
`.csproj` or `.sln` above it, so the Code keys work. It needs a few seconds to
load the project ("Roslyn project initialization complete"). CSharpier formats
on save.

| Command                     | Action                                   |
| --------------------------- | ---------------------------------------- |
| `dotnet new console -o .`   | New console app in the current folder    |
| `<leader>r`                 | Save, build and run in the terminal      |
| `dotnet run`                | Build and run (`<M-t>` for the terminal) |
| `dotnet build`              | Build only, errors in the terminal       |
| `dotnet test`               | Run tests                                |
| `dotnet add package <name>` | Add a NuGet package                      |

## Debugging (C#)

Set a breakpoint, then `<F5>`. It runs `dotnet build`, starts the program in
the project folder (like `dotnet run`), and stops at the breakpoint. Values
show next to the code, and a panel opens at the bottom: variables (Scopes),
Watches, Breakpoints, Threads (call stack) and the REPL. `]v` / `[v` switch
tabs in it, `<CR>` jumps to a frame or breakpoint, `g?` lists its keys.

What the program prints (`Console.WriteLine`) shows in the output window left
of the panel. When the program ends the panel closes and the output stays;
`<leader>dv` hides it. It is output only: `Console.ReadLine` gets no input in
the debugger, use `dotnet run` in a terminal for that.

`<leader>dr` jumps into the REPL (the "immediate window"): while stopped, type
C# and press `<CR>`. `input.Length`, `input[0]`, `Foo(key)`, `Math.Max(a, b)`
and assignments (`key = "abc"`, `i++`) work, and so do the same expressions as
watches. The debugger can't do lambdas / LINQ, casts, `?:`, `$"..."` or `new`.

| Key                      | Action                                  |
| ------------------------ | --------------------------------------- |
| `<leader>db`             | Toggle breakpoint                       |
| `<leader>dB`             | Breakpoint with a condition (`n == 42`) |
| `<F5>` / `<leader>dc`    | Start / continue to the next breakpoint |
| `<F10>` / `<leader>dn`   | Step over (next line)                   |
| `<F11>` / `<leader>di`   | Step into the call                      |
| `<S-F11>` / `<leader>do` | Step out of the function                |
| `<leader>dq`             | Stop                                    |
| `<leader>dv`             | Show / hide the panel and output        |
| `<leader>dw`             | Watch the word under the cursor         |
| `<leader>dr`             | REPL: type C# to evaluate               |

## YAML (Kubernetes)

Files in `k8s/` or `kubernetes/`, or named `*.k8s.yaml`, are checked against
the Kubernetes schema.

## Maintenance

| Command                  | Action                   |
| ------------------------ | ------------------------ |
| `:lua vim.pack.update()` | Update plugins           |
| `:Mason`                 | Language servers / tools |
| `:checkhealth vim.lsp`   | Debug a language server  |

New machine, install the tools once:

```
:MasonInstall lua-language-server stylua rust-analyzer codelldb taplo gopls goimports marksman json-lsp yaml-language-server html-lsp htmx-lsp css-lsp prettierd roslyn-language-server csharpier netcoredbg
```

## Config files

| File                         | What's in it                         |
| ---------------------------- | ------------------------------------ |
| `init.lua`                   | Loads everything below, in order     |
| `lua/config/options.lua`     | Settings, leader key                 |
| `lua/config/keymaps.lua`     | General keys, `:RustHelp`            |
| `lua/config/autocmds.lua`    | Auto-commands                        |
| `lua/plugins/ui.lua`         | Gruvbox, color previews, icons       |
| `lua/plugins/files.lua`      | File browser (mini.files)            |
| `lua/plugins/tree.lua`       | File tree sidebar (nvim-tree)        |
| `lua/plugins/git.lua`        | Gitsigns                             |
| `lua/plugins/telescope.lua`  | Search                               |
| `lua/plugins/keyfinder.lua`  | `<leader>fk` key finder              |
| `lua/plugins/terminal.lua`   | Bottom terminal (`<M-t>`)            |
| `lua/plugins/panels.lua`     | Problems and Outline (trouble.nvim)  |
| `lua/plugins/cmp.lua`        | Completion (blink.cmp)               |
| `lua/plugins/pairs.lua`      | Closing brackets (mini.pairs)        |
| `lua/plugins/treesitter.lua` | Syntax highlighting                  |
| `lua/plugins/lsp.lua`        | Language servers, Mason, diagnostics |
| `lua/plugins/dap.lua`        | Debugger (nvim-dap, netcoredbg)      |
| `lua/plugins/rust.lua`       | rust-analyzer, Rust keys, crates     |
| `lua/plugins/tests.lua`      | Test panel (neotest)                 |
| `lua/plugins/format.lua`     | Format on save (conform)             |
| `rust/doc.md`                | Rust commands (`:RustHelp`)          |

New plugin: make a file in `lua/plugins/`, then add a `require` line to `init.lua`.
