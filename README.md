# emarch

My Omarchy/Arch dotfiles, managed with [GNU Stow](https://www.gnu.org/software/stow/).

## Install

1. Install Omarchy
2. `git clone --recurse-submodules <this repo> ~/emarch`
3. `cd ~/emarch && stow <package>...`
4. `./setup.sh` — one-time setup that isn't a config file

## Requirements

- stow
- tmuxp
- yazi — nvim's file explorer (`omarchy-pkg-add yazi`)

## Layout

Every top-level directory is a stow package whose contents mirror `$HOME`.
`.stowrc` pins `--target=$HOME`, so `stow <pkg>` from this directory is enough.

```
alacritty/  .config/alacritty/alacritty.toml    default + font size 10
git/        .gitconfig
hypr/       .config/hypr/bindings.lua           SUPER+SHIFT+A -> Claude
nvim/       .config/nvim/                       vim.pack config, yazi as file explorer;
                                                README.md is the <leader>h cheat sheet
omarchy/    .config/omarchy/                    shell.json, font-set hook,
                                                todoist plugin (submodule)
starship/   .config/starship.toml               powerline prompt in terminal colors,
                                                so it follows the Omarchy theme
tmux/       .config/tmux/tmux.conf              sources the omarchy default + sidebar hooks
            .config/tmux/sidebar.sh             session list down the left of every window;
                                                prefix+S toggles, j/k/Enter, 1-9 or click
tmuxp/      .config/tmuxp/*.yaml                session layouts, `tmuxp load <name>`

setup.sh                                        not a package: installs alacritty,
                                                makes it the default terminal
```

Packages hold **only what is actually overridden**. Anything byte-identical to
`/usr/share/omarchy/config/` belongs upstream, not here. To check for drift:

```sh
diff /usr/share/omarchy/config/alacritty/alacritty.toml \
     ~/emarch/alacritty/.config/alacritty/alacritty.toml
```

nvim is a hand-rolled `vim.pack` config, not the Omarchy LazyVim starter.
Plugins install on the first start and are pinned in `nvim-pack-lock.json`.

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

## Gotcha: `omarchy bar`

`omarchy bar ...` saves `~/.config/omarchy/shell.json` with `mktemp` + `mv`, which
replaces the symlink with a regular file. Changes made in the shell itself write
through the symlink and are fine. Capture the change and relink with:

```sh
cd ~/emarch && stow --adopt omarchy && git diff
```

## Not tracked

ghostty and foot are deliberately untracked: alacritty is the terminal
(set by `setup.sh`), so they just use the Omarchy defaults.

Personal odds and ends live in `~/.bkg`, not here (e.g. `xremap-config.yml` — the
package is installed but not running; xremap would read it from
`~/.config/xremap/config.yml`). The pre-stow zsh/waybar/starship leftovers are in
`~/.bkg/emarch-legacy/`.

Personal webapp launcher entries (`~/.local/share/applications/{Claude,ChatGPT,
Figma,GitHub,Tailscale,windows-vm}.desktop`) are untracked too. The Hyprland
webapp bindings don't depend on them — `omarchy-launch-webapp` reads the
*browser's* desktop file, not the app's.
