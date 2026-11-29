# Neovim cheat sheet

Leader is `Space`. Forgot a key? `<leader>fk` lists your own keys first (`mine`),
then Vim's built-in ones (`vim`). `<CR>` runs one of yours, or opens the help
page for a Vim key.

## Files (oil)

`-` opens the current file's folder as a buffer. Edit it like text, `:w` applies.

| Key           | Action                               |
| ------------- | ------------------------------------ |
| `-`           | Up a folder                          |
| `<CR>`        | Open file / folder                   |
| `<C-s>`       | Open in vertical split               |
| `g.`          | Hide / show dotfiles                 |
| `g?`          | All oil keys                         |
| type a name   | New file (end with `/` for a folder) |
| `dd`          | Delete                               |
| edit the name | Rename / move                        |

## File tree (fyler)

`_` opens / closes a tree of the project on the left. Edit it like oil: type a
name for a new file (end with `/` for a folder), `dd` deletes, edit a name to
rename. `:w` shows the changes, `y` applies them.

| Key               | Action                                |
| ----------------- | ------------------------------------- |
| `_`               | Open / close the tree                 |
| `<CR>`            | Open file / open or close folder      |
| `<BS>`            | Close the folder the cursor is in     |
| `-`               | Show the parent folder                |
| `.`               | Show only the folder under the cursor |
| `=`               | Back to where the tree started        |
| `<C-v>` / `<C-s>` | Open in vertical / horizontal split   |
| `gi`              | Hide / show the tree lines            |
| `q`               | Close                                 |

## Search

| Key          | Action          |
| ------------ | --------------- |
| `<leader>sf` | Files           |
| `<leader>sg` | Grep            |
| `<leader>sb` | Open buffers    |
| `<leader>sd` | Diagnostics     |
| `<leader>ss` | Symbols in file |
| `<leader>fk` | All keys        |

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

## Terminal

| Key          | Action                                     |
| ------------ | ------------------------------------------ |
| `<M-t>`      | Open / hide the terminal at the bottom     |
| `<C-\><C-n>` | Stop typing in it (then `<C-w>k` to go up) |

Hiding keeps the shell running. `exit` closes it for good.

## Completion

| Key               | Action               |
| ----------------- | -------------------- |
| `<C-n>` / `<C-p>` | Next / previous item |
| `<C-y>`           | Accept               |
| `<C-e>`           | Close                |
| `<C-space>`       | Open menu / docs     |
| `<Tab>`           | Next snippet field   |

## Git

| Key          | Action                 |
| ------------ | ---------------------- |
| `]h` / `[h`  | Next / previous change |
| `<leader>gp` | Preview change         |
| `<leader>gb` | Blame line             |

## Rust

`:RustHelp` lists the Rust commands: cargo, tests, errors in the quickfix list.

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
:MasonInstall lua-language-server stylua rust-analyzer gopls goimports marksman json-lsp yaml-language-server html-lsp htmx-lsp css-lsp prettierd
```

## Config files

| File                         | What's in it                         |
| ---------------------------- | ------------------------------------ |
| `init.lua`                   | Loads everything below, in order     |
| `lua/config/options.lua`     | Settings, leader key                 |
| `lua/config/keymaps.lua`     | General keys, `:RustHelp`            |
| `lua/config/autocmds.lua`    | Auto-commands                        |
| `lua/plugins/ui.lua`         | Gruvbox, color previews, icons       |
| `lua/plugins/oil.lua`        | File browser                         |
| `lua/plugins/fyler.lua`      | File tree (`_`)                      |
| `lua/plugins/git.lua`        | Gitsigns                             |
| `lua/plugins/telescope.lua`  | Search                               |
| `lua/plugins/keyfinder.lua`  | `<leader>fk` key finder              |
| `lua/plugins/terminal.lua`   | Bottom terminal (`<M-t>`)            |
| `lua/plugins/cmp.lua`        | Completion (blink.cmp)               |
| `lua/plugins/treesitter.lua` | Syntax highlighting                  |
| `lua/plugins/lsp.lua`        | Language servers, Mason, diagnostics |
| `lua/plugins/format.lua`     | Format on save (conform)             |
| `rust/doc.md`                | Rust commands (`:RustHelp`)          |

New plugin: make a file in `lua/plugins/`, then add a `require` line to `init.lua`.
