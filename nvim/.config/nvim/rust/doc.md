# Rust

Everything here needs a Cargo project (`cargo new name`): rust-analyzer only
checks code that belongs to one. A lone `.rs` file built with `rustc` gets no
checking. Some errors show as you type, the rest (clippy) when you save.
Editor keys for any language (`gd`, `grr`, `grn`, the panels, ...) are in the
main cheat sheet, `<leader>h`.

## Run

| Key         | Action                                                     |
| ----------- | ---------------------------------------------------------- |
| `<leader>r` | Build and run the project in the bottom terminal           |
| `<leader>R` | Pick what to run: a binary, example, test or bench         |
| `<leader>t` | Run the test under the cursor (in `main`: run the program) |
| `<leader>T` | Pick a test to run                                         |
| `grx`       | Do what the `▶ Run` line above `main` or a test says       |

Clippy builds in `target/rust-analyzer`, apart from `cargo`'s own
`target/debug`, so a run right after saving doesn't wait for it.

## Tests

A test runs in the background, then ✓ or ✗ shows next to it. When it fails,
its output pops up (moving the cursor closes it), and the panic message shows
as an error at the line that panicked: `]d` goes there, and the failures are in
the quickfix list too (`<M-j>` / `<M-k>`).

`<leader>u` opens the test panel on the right: every test in the project with
its last result. On a test, a module or a file:

| Key       | Action                                  |
| --------- | --------------------------------------- |
| `r`       | Run it                                  |
| `d`       | Debug it                                |
| `o`       | What it printed (`println!`, the panic) |
| `w`       | Watch: run it again every time you save |
| `J` / `K` | Next / previous failed test             |
| `i`       | Jump to its code                        |
| `<CR>`    | Open / close it                         |
| `u`       | Stop it                                 |
| `?`       | All keys                                |

## Code

| Key                       | Action                                                     |
| ------------------------- | ---------------------------------------------------------- |
| `K`                       | Docs. `K` again goes into them, with actions (go to type)  |
| `gra`                     | Code action / quick fix                                    |
| `<leader>ce`              | The compiler's full error for this line, as cargo shows it |
| `<leader>cE`              | Explain the error code on this line (`E0382`, ...)         |
| `<leader>cm`              | Expand the macro under the cursor                          |
| `<leader>co`              | Open docs.rs for the name under the cursor                 |
| `<leader>cp`              | Go to the parent module                                    |
| `<leader>cc`              | Open Cargo.toml                                            |
| `<M-S-Up>` / `<M-S-Down>` | Move the whole fn / struct / impl / match arm up / down    |

| Command                         | Action                                                  |
| ------------------------------- | ------------------------------------------------------- |
| `:RustLsp ssr a($x) ==>> b($x)` | Replace by structure, in the whole project              |
| `:RustLsp reloadWorkspace`      | Re-read Cargo.toml, when a new dependency isn't found   |
| `:RustLsp rebuildProcMacros`    | Rebuild proc macros (`#[derive(...)]` from your crates) |

## Debugging

`<F5>` asks what to debug (a binary or a test), then works like the C#
debugger in the main cheat sheet: same keys, same panel. `<leader>dd` debugs
the test or `main` under the cursor without asking. The debugger is codelldb:
a `Vec`, `String`, `HashMap` or `Option` shows its contents, not its insides.

## Cargo.toml

Each dependency shows its newest version at the end of its line. Completion
offers crate names, versions and features, and every Cargo.toml key
(`[profile.release]`, `edition`, ...). A wrong key or value is an error as you
type. On a dependency, `K` shows the crate's info and links, `gra` upgrades it.

## Cargo

Each one runs `cargo <name>` in a terminal split. If your program asks for
input, press `i` first so you can type.

| Command         | Action                                  |
| --------------- | --------------------------------------- |
| `:Crun`         | Run the project                         |
| `:Cbuild`       | Build                                   |
| `:Ccheck`       | Check for errors without building       |
| `:Ctest`        | Run all tests                           |
| `:Cbench`       | Run benchmarks                          |
| `:Cdoc`         | Build the docs (`:Cdoc --open` to view) |
| `:Cclean`       | Delete the `target/` folder             |
| `:Cupdate`      | Update dependencies                     |
| `:Cinstall`     | Install a binary crate                  |
| `:Csearch name` | Search crates.io                        |
| `:Cargo args`   | Any other cargo command                 |

Extra words go to cargo, e.g. `:Crun -- --port 8080` or `:Ctest my_test`.

## Errors in the quickfix list

`:make` runs `cargo` and puts every error in the quickfix list. Jump through
them with `<M-j>` / `<M-k>`, `:copen` shows the list.

| Command        | Action                      |
| -------------- | --------------------------- |
| `:make build`  | Build, errors to quickfix   |
| `:make check`  | Check, errors to quickfix   |
| `:make clippy` | Clippy lints to quickfix    |
| `:make test`   | Tests, failures to quickfix |

## Tests in a terminal split

| Command      | Action                        |
| ------------ | ----------------------------- |
| `:RustTest`  | Run the test under the cursor |
| `:RustTest!` | Run all tests                 |

## Formatting

Saving formats the file with nightly rustfmt (needs `rustup toolchain install
nightly --component rustfmt`). Its settings come from `rustfmt.toml` in the
project or a parent folder, or `~/.config/rustfmt/rustfmt.toml`. Nightly allows
the unstable options, e.g. `brace_style`. `:Cargo +nightly fmt` formats every
file in the project the same way.

## Other

| Command    | Action                                           |
| ---------- | ------------------------------------------------ |
| `:RustRun` | Compile and run one file that isn't in a project |

Full docs: `:help ft_rust`, `:help rustaceanvim`
