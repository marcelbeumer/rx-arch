#!/usr/bin/env bash
set -e

script_path="$(readlink -f "$0")"
script_dir="$(dirname "$script_path")"
cd "$script_dir"

# Like install.sh, but copies files instead of symlinking so that tools that
# don't handle symlinks (ai-jail, etc.) see real files.
copy() {
  [[ -L "$2" ]] && rm "$2"
  [[ -e "$2" ]] && { echo "ERROR: $2 exists"; return 1; }
  cp -r "$1" "$2"
}

for file in dotfiles/*; do
  [[ -e "$file" ]] || continue
  name=$(basename "$file")
  copy "$script_dir/$file" "$HOME/.$name"
done

mkdir -p "$HOME/.config"
for dir in config/*; do
  [[ -d "$dir" ]] || continue
  copy "$script_dir/$dir" "$HOME/.config/$(basename "$dir")"
done

mkdir -p $HOME/.local/share/applications
for file in xdg-applications/*.desktop; do
  [[ -f "$file" ]] || continue
  name=$(basename "$file")
  [[ "$name" == "." || "$name" == ".." ]] && continue
  copy "$script_dir/$file" "$HOME/.local/share/applications/$name"
done

# Shared chat workspace instructions.
mkdir -p "$HOME/dev/chat"
mkdir -p "$HOME/dev/chat-archive" # manual copy/move
copy "$script_dir/agents/chat/AGENTS.md" "$HOME/dev/chat/AGENTS.md"

# Expose the whole arch tree at ~/.local/share/rx so that both the wrapper
# scripts (rx/bin) and the agent config (rx/agents) resolve from one namespace.
# State/auth/sessions live separately under ~/.local/state/rx.
mkdir -p "$HOME/.local/share"
[[ -L "$HOME/.local/share/rx" ]] && rm "$HOME/.local/share/rx"
rm -rf "$HOME/.local/share/rx"
mkdir -p "$HOME/.local/share/rx"
cp -r "$script_dir"/. "$HOME/.local/share/rx/"
rm -rf "$HOME/.local/share/rx/.git"
mkdir -p "$HOME/.local/state/rx"

# Apply theme (uses persisted theme or default).
theme=$(cat "$HOME/.local/state/rx/theme" 2>/dev/null || echo default)
"$script_dir/bin/rx-theme" "$theme"

"$script_dir/scripts/setup-ai-jail.sh"
