#!/bin/bash
# One-time machine setup that isn't a config file. Safe to re-run.

set -euo pipefail

# Alacritty is the terminal. Omarchy defaults to foot and doesn't ship
# alacritty, so install it and make it the xdg-terminal-exec default.
omarchy-pkg-add alacritty
omarchy-default-terminal alacritty

# .NET 10 SDK for C#. The Roslyn language server (Mason's
# roslyn-language-server) can't be installed with an older SDK. The
# targeting pack is listed because dotnet-targeting-pack-8.0 satisfies the
# SDK's dependency, leaving net10.0 builds failing with NETSDK1226.
omarchy-pkg-add dotnet-sdk dotnet-targeting-pack
