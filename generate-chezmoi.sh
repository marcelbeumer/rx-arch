#!/usr/bin/env bash
set -euo pipefail

# Build the chezmoi/ source dir as a snapshot of the repo's tracked files,
# mapped into chezmoi's dot_-prefixed layout. Run from anywhere inside the repo.
cd "$(git rev-parse --show-toplevel)"

DEST=chezmoi
rm -rf "$DEST"
mkdir -p "$DEST"

# Copy every tracked file under $src (a directory) into $DEST/$dst.
tracked_copy() {
  local src="$1" dst="$2"
  git ls-files -z -- "$src" | while IFS= read -r -d '' f; do
    rel="${f#"$src"/}"
    mkdir -p "$DEST/$dst/$(dirname "$rel")"
    cp -rL "$f" "$DEST/$dst/$rel"
  done
}

# Home dotfiles: dotfiles/X -> ~/.X  =>  dot_X (top-level component renamed)
for d in dotfiles/*; do
  [[ -e "$d" ]] || continue
  name=$(basename "$d")
  if [[ -d "$d" ]]; then
    tracked_copy "$d" "dot_$name"
  else
    cp -rL "$d" "$DEST/dot_$name"
  fi
done

# Home manifest (non-hidden): repo-root installed-packages.txt -> ~/installed-packages.txt
cp -rL installed-packages.txt "$DEST/installed-packages.txt"

# Home config: config/X -> ~/.config/X  =>  dot_config/X
tracked_copy config dot_config

# Agents (home targets):
tracked_copy agents/opencode dot_config/opencode
tracked_copy agents/pi       dot_pi
tracked_copy agents/chat     dev/chat

# Desktop entries.
tracked_copy xdg-applications dot_local/share/applications

# The rx namespace (single source of truth at ~/.local/share/rx).
tracked_copy themes    dot_local/share/rx/themes
tracked_copy agents    dot_local/share/rx/agents
tracked_copy dotfiles/agents dot_local/share/rx/dotfiles/agents
tracked_copy config/herdr   dot_local/share/rx/config/herdr

# bin scripts are executable: chezmoi needs the executable_ attribute prefix.
# Skip the symlink managers (rx-agents-link/-unlink/-status): chezmoi copies
# agent config directly, so they're obsolete in the chezmoi world.
mkdir -p "$DEST/dot_local/share/rx/bin"
git ls-files -z -- bin | while IFS= read -r -d '' f; do
  rel="${f#bin/}"
  case "$rel" in
    rx-agents-link|rx-agents-unlink|rx-agents-status) continue ;;
  esac
  mkdir -p "$DEST/dot_local/share/rx/bin/$(dirname "$rel")"
  cp -rL "$f" "$DEST/dot_local/share/rx/bin/executable_$rel"
done

# Drop nested .gitignore files (git hygiene for the old symlink world only;
# they must not become git rules inside the chezmoi source, and their targets
# in $HOME aren't git repos).
rm -f \
  "$DEST/dot_config/herdr/.gitignore" \
  "$DEST/dot_config/ai-jail/.gitignore" \
  "$DEST/dot_pi/agent/.gitignore" \
  "$DEST/dot_local/share/rx/agents/pi/agent/.gitignore" \
  "$DEST/dot_local/share/rx/config/herdr/.gitignore"

# --- .chezmoiignore (target-relative paths, matched with doublestar) ---------
cat > "$DEST/.chezmoiignore" <<'EOF'
# Runtime state and secrets. Never managed by chezmoi.

# OpenCode credential (auto-generated secret)
.config/opencode/service.json

# Pi agent runtime state
.pi/agent/auth.json
.pi/agent/models-store.json
.pi/agent/sessions/
.pi/agent/npm/
.pi/agent/bin/

# herdr runtime state (sockets, logs, session snapshots)
.config/herdr/.plugins.lock
.config/herdr/herdr.sock
.config/herdr/herdr.sock.agent
.config/herdr/herdr-server.sock
.config/herdr/herdr-client.sock
.config/herdr/herdr-server.log
.config/herdr/herdr-client.log
.config/herdr/session.json
.config/herdr/session-snapshots/

# Theme output files written by rx-theme (gitignored upstream too)
.config/alacritty/theme.toml
.config/kitty/theme.conf
.config/mako/theme
.config/niri/theme.kdl
.config/rofi/theme.rasi
.config/swayosd/theme.css
.config/waybar/theme.css
EOF

# --- empty state dirs via .keep sentinels (chezmoi can't create empty dirs) --
mkdir -p \
  "$DEST/dot_local/state/rx" \
  "$DEST/dot_local/state/opencode" \
  "$DEST/dot_local/share/opencode" \
  "$DEST/dev/chat-archive"
: > "$DEST/dot_local/state/rx/.keep"
: > "$DEST/dot_local/state/opencode/.keep"
: > "$DEST/dot_local/share/opencode/.keep"
: > "$DEST/dev/chat-archive/.keep"

# --- run_once_setup-rx.sh ---------------------------------------------------
cat > "$DEST/run_once_setup-rx.sh" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

# Apply theme (uses persisted theme, or default on first install).
theme=$(cat "$HOME/.local/state/rx/theme" 2>/dev/null || echo default)
"$HOME/.local/share/rx/bin/rx-theme" "$theme"
EOF
chmod +x "$DEST/run_once_setup-rx.sh"

echo "built $DEST"
