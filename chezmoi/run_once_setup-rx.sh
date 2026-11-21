#!/usr/bin/env bash
set -euo pipefail

# Apply theme (uses persisted theme, or default on first install).
theme=$(cat "$HOME/.local/state/rx/theme" 2>/dev/null || echo default)
"$HOME/.local/share/rx/bin/rx-theme" "$theme"
