# emarch

My Omarchy/Arch dotfiles, managed with [GNU Stow](https://www.gnu.org/software/stow/).

## Install

1. Install Omarchy
2. `git clone --recurse-submodules <this repo> ~/emarch`
3. `cd ~/emarch && ./install/install.sh`
4. `cd ~/emarch && stow <package>...`

## Requirements

- nvim >0.12 (LazyVim, via Omarchy)
- stow

## Layout

Every top-level directory is a stow package whose contents mirror `$HOME`.
`.stowrc` pins `--target=$HOME`, so `stow <pkg>` from this directory is enough.

```
alacritty/  .config/alacritty/alacritty.toml    default + font size 10
claude/     .local/share/applications/          Claude.desktop + icon
foot/       .config/foot/foot.ini               default + font size 10
ghostty/    .config/ghostty/config              default + font size 10
git/        .gitconfig
hypr/       .config/hypr/bindings.lua           SUPER+SHIFT+A -> Claude
omarchy/    .config/omarchy/                    shell.json, font-set hook,
                                                todoist plugin (submodule)
tmux/       .config/tmux/tmux.conf              sources the omarchy default,
                                                then tmux-resurrect
xdg/        .config/xdg-terminals.list
xremap/     .config/xremap/config.yml
```

Packages hold **only what is actually overridden**. Anything byte-identical to
`/usr/share/omarchy/config/` belongs upstream, not here. To check for drift:

```sh
diff /usr/share/omarchy/config/foot/foot.ini ~/emarch/foot/.config/foot/foot.ini
```

nvim is not tracked — this machine runs the Omarchy LazyVim starter. The old
hand-rolled `vim.pack` config is in history at `ae361f8`.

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

## Gotcha: `omarchy font set`

`omarchy-font-set` rewrites `~/.config/{alacritty,ghostty,foot}` with `sed -i`,
which **replaces a symlink with a regular file** — silently un-stowing those
configs and orphaning the copies here.

`omarchy/.config/omarchy/hooks/font-set.d/10-restow-emarch` runs afterwards and
repairs it with `stow --adopt`. Check `git diff` after changing fonts: omarchy
hardcodes `size=9` for foot, and its `family = ".*"` sed is greedy enough to
drop alacritty's `style = "Regular"` field.
