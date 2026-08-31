#!/bin/bash

set -eEo pipefail

CONFIGS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$CONFIGS_DIR/addon-packages.sh"
source "$CONFIGS_DIR/tmux-resurrect.sh"
