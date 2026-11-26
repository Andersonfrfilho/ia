#!/usr/bin/env bash
# Links the versioned global files into ~/.claude and merges settings.json.
# Existing files are moved to *.bak first. Safe to run again.
set -euo pipefail

SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(dirname "$SOURCE_DIR")"
TARGET_DIR="${CLAUDE_HOME:-$HOME/.claude}"
LINKED_ITEMS=(CLAUDE.md RTK.md CLAUDE-omc.md standards hooks)

mkdir -p "$TARGET_DIR"
for item in "${LINKED_ITEMS[@]}"; do
  target="$TARGET_DIR/$item"
  if [ -e "$target" ] && [ ! -L "$target" ]; then mv "$target" "$target.bak"; fi
  ln -sfn "$SOURCE_DIR/$item" "$target"
  echo "linked $target"
done

# ~/.claude/rules -> repository root (rules/, codex/, global/)
target="$TARGET_DIR/rules"
if [ -e "$target" ] && [ ! -L "$target" ]; then mv "$target" "$target.bak"; fi
ln -sfn "$REPO_DIR" "$target"
echo "linked $target"

# settings.json = existing * base * linux overlay * machine-specific directories
settings="$TARGET_DIR/settings.json"
[ -f "$settings" ] || echo '{}' > "$settings"
tmp="$(mktemp)"
jq -s --arg dir "${PERSONAL_DIR:-$HOME/Documents/personal}" \
  '.[0] * .[1] * .[2] * {permissions: {additionalDirectories: [$dir]}}' \
  "$settings" "$SOURCE_DIR/settings.base.json" "$SOURCE_DIR/settings.linux.json" > "$tmp"
mv "$tmp" "$settings"
echo "merged $settings"

# Global gitignore versionado; vale para todos os repositórios desta máquina.
git config --global core.excludesfile "$SOURCE_DIR/gitignore_global"
echo "git core.excludesfile -> $SOURCE_DIR/gitignore_global"

# Limpeza diária de worktrees mesclados e builds de preview (systemd de usuário, só Linux).
if command -v systemctl >/dev/null && systemctl --user show-environment >/dev/null 2>&1; then
  unit_dir="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
  mkdir -p "$unit_dir"
  for unit in cleanup-worktrees.service cleanup-worktrees.timer; do
    ln -sfn "$SOURCE_DIR/systemd/$unit" "$unit_dir/$unit"
  done
  systemctl --user daemon-reload
  systemctl --user enable --now cleanup-worktrees.timer
  echo "enabled cleanup-worktrees.timer"
fi
