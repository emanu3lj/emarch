#!/bin/bash

set -eEo pipefail

echo "Installing addon packages..."

yay -S --noconfirm xremap-x11-bin
