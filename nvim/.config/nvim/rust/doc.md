# Rust commands

These come with Neovim and work in any `.rs` file. Editor keys (`gd`, `K`,
`gra`, ...) are in the main cheat sheet, `<leader>h`.

Errors only show inside a Cargo project (`cargo new name`). A lone `.rs` file
built with `rustc` gets no checking. Some errors show as you type, the rest
when you save.

## Cargo

Each one runs `cargo <name>` in the project and shows the output.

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

## Tests

| Command      | Action                        |
| ------------ | ----------------------------- |
| `:RustTest`  | Run the test under the cursor |
| `:RustTest!` | Run all tests                 |

## Other

| Command    | Action                                           |
| ---------- | ------------------------------------------------ |
| `:RustFmt` | Format the file (already happens on save)        |
| `:RustRun` | Compile and run one file that isn't in a project |

Full docs: `:help ft_rust`
