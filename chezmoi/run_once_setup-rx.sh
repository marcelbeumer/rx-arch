#!/usr/bin/env bash
set -euo pipefail

# Runtime state dirs (empty by design; not managed by chezmoi).
mkdir -p \
  "$HOME/.local/state/rx" \
  "$HOME/.local/state/opencode" \
  "$HOME/.local/share/opencode" \
  "$HOME/dev/chat-archive"

# Apply theme (uses persisted theme, or default on first install).
theme=$(cat "$HOME/.local/state/rx/theme" 2>/dev/null || echo default)
"$HOME/.local/share/rx/bin/rx-theme" "$theme"
