# emarch

My Omarchy/Arch dotfiles, managed with [GNU Stow](https://www.gnu.org/software/stow/).

## Install

1. Install Omarchy
2. `git clone --recurse-submodules <this repo> ~/emarch`
3. `cd ~/emarch && stow <package>...`

## Requirements

- nvim >0.12 (LazyVim, via Omarchy)
- stow

## Layout

Every top-level directory is a stow package whose contents mirror `$HOME`.
`.stowrc` pins `--target=$HOME`, so `stow <pkg>` from this directory is enough.

```
alacritty/  .config/alacritty/alacritty.toml    default + font size 10
git/        .gitconfig
hypr/       .config/hypr/bindings.lua           SUPER+SHIFT+A -> Claude
omarchy/    .config/omarchy/                    shell.json, font-set hook,
                                                todoist plugin (submodule)
tmux/       .config/tmux/tmux.conf              sources the omarchy default,
                                                then tmux-resurrect
xdg/        .config/xdg-terminals.list
```

Packages hold **only what is actually overridden**. Anything byte-identical to
`/usr/share/omarchy/config/` belongs upstream, not here. To check for drift:

```sh
diff /usr/share/omarchy/config/alacritty/alacritty.toml \
     ~/emarch/alacritty/.config/alacritty/alacritty.toml
```

nvim is not tracked — this machine runs the Omarchy LazyVim starter. The old
hand-rolled `vim.pack` config is in history at `ae361f8`.

Not stow packages:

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

`omarchy-font-set` rewrites `~/.config/alacritty/alacritty.toml` with `sed -i`,
which **replaces a symlink with a regular file** — silently un-stowing it and
orphaning the copy here.

`omarchy/.config/omarchy/hooks/font-set.d/10-restow-emarch` runs afterwards and
repairs it with `stow --adopt`. Check `git diff` after changing fonts — omarchy's
`family = ".*"` sed is greedy enough to drop alacritty's `style = "Regular"` field.

ghostty and foot are deliberately untracked: alacritty is the terminal
(`xdg-terminals.list`), so they just use the Omarchy defaults.

Personal odds and ends live in `~/.bkg`, not here (e.g. `xremap-config.yml` — the
package is installed but not running; xremap would read it from
`~/.config/xremap/config.yml`).

Personal webapp launcher entries (`~/.local/share/applications/{Claude,ChatGPT,
Figma,GitHub,Tailscale,windows-vm}.desktop`) are untracked too. The Hyprland
webapp bindings don't depend on them — `omarchy-launch-webapp` reads the
*browser's* desktop file, not the app's.
