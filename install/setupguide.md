# Omarchy After-Install Personal Setup Guide

A guide for writing a personal post-install script on top of Omarchy, following the same patterns the installer uses.

---

## How Omarchy's installer works (quick recap)

The installer lives at `~/.local/share/omarchy/install/` and runs in phases:

1. **helpers** — load utilities (`run_logged`, `gum` UI, error traps)
2. **preflight** — guards, logging start, first-run marker
3. **packaging** — `pacman`/AUR installs
4. **config** — dotfiles, git, ssh, hardware tweaks
5. **login** — SDDM, Plymouth, hibernation
6. **post-install** — cleanup, reboot prompt

Each step is a plain `.sh` file sourced inside a clean subshell via `run_logged`. You can use this exact pattern in your own script.

---

## Recommended structure for your setup script

```
~/emarch/
├── setup.sh          ← entry point
├── packages.list     ← extra packages to install
├── config/
│   ├── git.sh
│   ├── ssh.sh
│   ├── dotfiles.sh
│   └── apps.sh
└── setupguide.md     ← this file
```

---

## Entry point: `setup.sh`

```bash
#!/bin/bash
set -eEo pipefail

SETUP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SETUP_LOG="$HOME/.local/state/omarchy/personal-setup.log"

mkdir -p "$(dirname "$SETUP_LOG")"

run_step() {
  local script="$1"
  echo "[$(date '+%H:%M:%S')] $script" | tee -a "$SETUP_LOG"
  bash -c "source '$script'" >> "$SETUP_LOG" 2>&1
}

# Packages
run_step "$SETUP_DIR/config/packages.sh"

# Config
run_step "$SETUP_DIR/config/git.sh"
run_step "$SETUP_DIR/config/ssh.sh"
run_step "$SETUP_DIR/config/dotfiles.sh"
run_step "$SETUP_DIR/config/apps.sh"

echo "Done. Log at $SETUP_LOG"
```

Make it executable: `chmod +x ~/emarch/setup.sh`

---

## Step scripts

### `config/packages.sh` — install extra tools

```bash
# Read package list, skip comments and blank lines
mapfile -t packages < <(grep -v '^#' "$SETUP_DIR/../packages.list" | grep -v '^$')
omarchy-pkg-add "${packages[@]}"
```

`packages.list` example:
```
# Dev tools
neovim
lazygit
ripgrep

# Comms
signal-desktop
```

`omarchy-pkg-add` handles both pacman and AUR (yay) — use it instead of calling pacman directly.

### `config/git.sh` — global git config

```bash
git config --global user.name  "Emanuel"
git config --global user.email "your@email.com"
git config --global core.editor "nvim"
git config --global pull.rebase true
```

### `config/ssh.sh` — SSH key and config

```bash
# Generate key if it doesn't exist
if [[ ! -f ~/.ssh/id_ed25519 ]]; then
  ssh-keygen -t ed25519 -C "your@email.com" -f ~/.ssh/id_ed25519 -N ""
fi

# Ensure agent socket is configured
grep -q "AddKeysToAgent" ~/.ssh/config 2>/dev/null || cat >> ~/.ssh/config <<'EOF'
Host *
  AddKeysToAgent yes
  IdentityFile ~/.ssh/id_ed25519
EOF
```

### `config/dotfiles.sh` — symlink your dotfiles

```bash
# Clone dotfiles repo if not already there
if [[ ! -d ~/dotfiles ]]; then
  git clone git@github.com:youruser/dotfiles.git ~/dotfiles
fi

# Symlink configs into place
ln -snf ~/dotfiles/.zshrc ~/.zshrc
ln -snf ~/dotfiles/.config/nvim ~/.config/nvim
# etc.
```

Use `ln -snf` (force + no-dereference) — same pattern Omarchy uses internally.

### `config/apps.sh` — app-level config

```bash
# Set default browser
xdg-settings set default-web-browser chromium.desktop

# Set Omarchy theme
omarchy-theme-set "Tokyo Night"

# Enable services you need
sudo systemctl enable --now docker
```

---

## Useful Omarchy utilities available in your scripts

| Command | What it does |
|---|---|
| `omarchy-pkg-add <pkg...>` | Install packages via pacman/AUR |
| `omarchy-pkg-remove <pkg...>` | Remove packages |
| `omarchy-theme-set "<name>"` | Switch Omarchy theme |
| `omarchy-refresh-sddm` | Rebuild SDDM theme |
| `chrootable_systemctl_enable <svc>` | Enable service (chroot-safe) |
| `notify-send "title" "body"` | Desktop notification |

---

## Running at first login (optional)

To hook into Omarchy's first-run system, drop a `.hook` file in:

```
~/.local/share/omarchy/install/first-run/my-setup.hook
```

The hook is just a bash script that will be sourced the first time you log in after a fresh install. See `install/first-run/welcome.sh` or `install/first-run/firewall.sh` for examples.

Alternatively, just run `~/emarch/setup.sh` manually from a terminal after first boot.

---

## Idempotency tips

Write each step so it's safe to run twice:

- Use `[[ ! -f path ]]` before creating files
- Use `ln -snf` instead of `ln -s` (overwrites existing symlinks)
- Use `git config --global` (idempotent by design)
- Use `grep -q ... || cat >> file` to append only if not already present
- Check `command -v tool` before installing if you're not sure it's missing
