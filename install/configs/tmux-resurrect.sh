#!/bin/bash

set -eEo pipefail

PLUGIN_DIR="$HOME/.config/tmux/plugins/tmux-resurrect"
SAVE_DIR="$HOME/.local/share/tmux/resurrect"

mkdir -p "$SAVE_DIR"

if [[ ! -d $PLUGIN_DIR ]]; then
  git clone --depth=1 https://github.com/tmux-plugins/tmux-resurrect "$PLUGIN_DIR"
else
  git -C "$PLUGIN_DIR" pull --ff-only
fi

TMUX_CONF="$HOME/.config/tmux/tmux.conf"

grep -q "tmux-resurrect" "$TMUX_CONF" || cat >> "$TMUX_CONF" <<'EOF'

# tmux-resurrect — save: prefix + Ctrl-s  restore: prefix + Ctrl-r
set -g @resurrect-dir '$HOME/.local/share/tmux/resurrect'
run '~/.config/tmux/plugins/tmux-resurrect/resurrect.tmux'
EOF

echo "tmux-resurrect installed. Save: prefix+Ctrl-s  Restore: prefix+Ctrl-r"
