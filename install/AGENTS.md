# emarch/install — Agent context

Personal post-install layer on top of [Omarchy](https://github.com/basecamp/omarchy), an opinionated Arch Linux desktop setup. Runs after Omarchy's own installer and applies Emanuel's personal config.

## Repo layout

```
emarch/install/
├── install.sh          ← entry point; sources configs/all.sh
├── configs/
│   ├── all.sh            ← sources each config step in order
│   └── addon-packages.sh ← AUR/pacman extras (e.g. xremap-x11-bin)
├── INSTALL.md          ← notes on what each installed tool does
└── setupguide.md       ← patterns and idempotency tips for step scripts
```

## Omarchy installer phases (reference)

Omarchy's own installer lives at `~/.local/share/omarchy/install/` and runs in this order:

1. **helpers** — `run_logged`, `gum` UI, error traps (`errors.sh`, `logging.sh`)
2. **preflight** — guards, logging start, first-run marker
3. **packaging** — pacman/AUR installs via `omarchy-pkg-add`
4. **config** — dotfiles, git, SSH, hardware tweaks; each a `.sh` file sourced via `run_logged`
5. **login** — SDDM, Plymouth, hibernation
6. **post-install** — cleanup, reboot prompt

Each step is a plain `.sh` sourced inside a clean subshell via `run_logged`. The `catch_errors` trap shows the log tail on failure.

## Conventions

### Step scripts (in `configs/`)
- Plain bash, `set -eEo pipefail` at top.
- **Idempotent** — safe to run twice. Guard with `[[ ! -f path ]]`, `command -v tool`, or `grep -q pattern file` before acting.
- Use `omarchy-pkg-add <pkg...>` for packages — wraps pacman + AUR. Never call `yay -S` or `pacman -S` directly.
- Use `ln -snf` for symlinks (force, no-dereference) — matches Omarchy's internal pattern.
- Enable services: `sudo systemctl enable --now <svc>`.
- Scripts are sourced with stdout/stderr redirected to log — plain `echo` is fine inside steps; no `gum` calls.

### Adding a new step
1. Create `configs/<name>.sh` (idempotent).
2. Add `source "$CONFIGS_DIR/<name>.sh"` to `configs/all.sh`.
3. Add a one-liner to `INSTALL.md` noting the tool and why it's installed.

### Omarchy utilities available in scripts
| Command | Purpose |
|---|---|
| `omarchy-pkg-add <pkg...>` | Install packages via pacman/AUR |
| `omarchy-pkg-remove <pkg...>` | Remove packages |
| `omarchy-theme-set "<name>"` | Switch Omarchy theme |
| `omarchy-refresh-sddm` | Rebuild SDDM theme |
| `chrootable_systemctl_enable <svc>` | Enable service (chroot-safe) |

### First-run hooks
Drop a `.hook` bash file in `~/.local/share/omarchy/install/first-run/` to run at first login after a fresh install. See `firewall.sh` or `welcome.sh` there for examples.

## Key paths

| Path | Purpose |
|---|---|
| `~/.local/share/omarchy/install/` | Omarchy installer source |
| `~/.local/state/omarchy/` | Omarchy runtime state and logs |
| `~/.local/share/omarchy/install/first-run/` | First-login hooks |
| `~/.config/hypr/` | Hyprland window manager config |
| `~/.config/waybar/` | Status bar config |
| `~/.config/tmux/tmux.conf` | Tmux config |
| `~/emarch/nvim/` | Neovim config |
