# emarch

My Omarchy/Arch dotfiles, managed with [GNU Stow](https://www.gnu.org/software/stow/).

## Install

1. Install Omarchy
2. `git clone --recurse-submodules <this repo> ~/emarch`
3. `cd ~/emarch && ./install/install.sh`
4. `cd ~/emarch && stow <package>...`

## Requirements

- nvim >0.12
- stow

## Layout

Every top-level directory is a stow package whose contents mirror `$HOME`.
`.stowrc` pins `--target=$HOME`, so `stow <pkg>` from this directory is enough.

```
alacritty/  .config/alacritty/alacritty.toml
claude/     .local/share/applications/Claude.desktop + icon
foot/       .config/foot/foot.ini
ghostty/    .config/ghostty/config
git/        .gitconfig, .config/git/config
hypr/       .config/hypr/bindings.lua
nvim/       .config/nvim/            (hand-rolled, vim.pack)
omarchy/    .config/omarchy/         (shell.json + plugins submodule)
starship/   .config/starship.toml
tmux/       .config/tmux/tmux.conf
xdg/        .config/xdg-terminals.list
xremap/     .config/xremap/config.yml
```

Not stow packages:

- `install/` — bootstrap scripts
- `default/`, `dotfiles/` — pre-stow legacy (waybar script, oh-my-zsh `.zshrc`)

## Usage

```sh
cd ~/emarch
stow tmux            # link one package
stow -D tmux         # unlink
stow -R tmux         # relink after moving files
stow -n -v2 tmux     # dry run
```

## Adding a config

Add the file under the package at its path relative to `$HOME`, then restow:

```sh
mkdir -p ~/emarch/btop/.config/btop
mv ~/.config/btop/btop.conf ~/emarch/btop/.config/btop/
cd ~/emarch && stow btop
```

Or let stow do the move with `stow --adopt btop` — but check `git diff` afterwards,
since adopt overwrites the repo copy with whatever is currently live.
