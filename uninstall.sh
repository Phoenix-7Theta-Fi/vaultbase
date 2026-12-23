#!/usr/bin/env bash
set -euo pipefail
rm -rf "$HOME/.local/share/vaultbase"
rm -f "$HOME/.local/bin/vaultbase" "$HOME/.local/share/applications/vaultbase.desktop"
echo "VaultBase removed. Workspace and API-key configuration were left in ~/.vaultbase-workspace.json and ~/.vaultbase-config.json."
