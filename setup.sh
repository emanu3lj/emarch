#!/bin/bash
# One-time machine setup that isn't a config file. Safe to re-run.

set -euo pipefail

# Alacritty is the terminal. Omarchy defaults to foot and doesn't ship
# alacritty, so install it and make it the xdg-terminal-exec default.
omarchy-pkg-add alacritty
omarchy-default-terminal alacritty
