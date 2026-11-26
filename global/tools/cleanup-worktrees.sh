#!/usr/bin/env bash
# Removes git worktrees and local preview builds that no longer hold unique work.
# A worktree goes only when it is clean, its commit is already in origin/main|master|staging,
# no process runs inside it and nothing in it changed for IDLE_DAYS. Everything else stays.
# Usage: cleanup-worktrees.sh [--apply]    (without --apply it only reports)
set -uo pipefail

PERSONAL_DIR="${PERSONAL_DIR:-$HOME/Documents/personal}"
IDLE_DAYS="${IDLE_DAYS:-7}"
BASE_BRANCHES=(main master staging)
SLIM_DIRECTORIES=(node_modules dist .vite .turbo coverage)
SLIM_EXTENSIONS=(glb gltf png jpg jpeg webp ktx2 hdr exr bin wav ogg mp3 map wasm zip tgz)
LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/cleanup-worktrees"

IS_APPLY=false
[ "${1:-}" = "--apply" ] && IS_APPLY=true
CUTOFF_DATE="$(date -d "-$IDLE_DAYS days" +%F)"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/$(date +%F).log"
PATHS_IN_USE="$(for link in /proc/[0-9]*/cwd; do readlink "$link" 2>/dev/null; done | sort -u)"
REMOVED_LIST="$(mktemp)"
trap 'rm -f "$REMOVED_LIST"' EXIT

log() { echo "$(date '+%F %T') $*" | tee -a "$LOG_FILE"; }

is_in_use() {
  local path=$1 used
  while IFS= read -r used; do
    [[ "$used" == "$path" || "$used" == "$path"/* ]] && return 0
  done <<<"$PATHS_IN_USE"
  return 1
}

was_touched_recently() {
  find "$1" -maxdepth 3 \( -name node_modules -o -name .git \) -prune -o -newermt "$CUTOFF_DATE" -print -quit 2>/dev/null | grep -q .
}

is_merged() {
  local repository=$1 head=$2 branch reference cherry_output
  for branch in "${BASE_BRANCHES[@]}"; do
    reference="origin/$branch"
    git -C "$repository" rev-parse --verify -q "$reference" >/dev/null || continue
    git -C "$repository" merge-base --is-ancestor "$head" "$reference" 2>/dev/null && return 0
    git -C "$repository" merge-base "$head" "$reference" >/dev/null 2>&1 || continue
    # squash or rebase merge: every commit already has an equivalent patch in the base
    cherry_output="$(git -C "$repository" cherry "$reference" "$head" 2>/dev/null)" || continue
    grep -q '^+' <<<"$cherry_output" || return 0
  done
  return 1
}

skip_reason() {
  local repository=$1 worktree=$2 head
  is_in_use "$worktree" && { echo "in use"; return; }
  [ -n "$(git -C "$worktree" status --porcelain 2>/dev/null | head -1)" ] && { echo "uncommitted changes"; return; }
  head="$(git -C "$worktree" rev-parse HEAD 2>/dev/null)" || { echo "unreadable"; return; }
  is_merged "$repository" "$head" || { echo "not merged"; return; }
  was_touched_recently "$worktree" && { echo "changed in the last $IDLE_DAYS days"; return; }
}

remove_worktree() {
  local repository=$1 worktree=$2
  if ! $IS_APPLY; then
    log "would remove $worktree"
  elif git -C "$repository" worktree remove "$worktree" 2>>"$LOG_FILE"; then
    log "removed $worktree"
  else
    log "refused by git, kept $worktree"
    return
  fi
  basename "$worktree" >>"$REMOVED_LIST"
}

list_secondary_worktrees() {
  # first entry is the main checkout; locked and prunable entries are left to git
  git -C "$1" worktree list --porcelain | awk '
    /^worktree /{path=substr($0,10)} /^(locked|prunable)/{skip[path]=1}
    /^$/{if (count++ && !skip[path]) print path}'
}

clean_repository() {
  local repository=$1 worktree reason
  git -C "$repository" fetch -q origin 2>/dev/null
  while IFS= read -r worktree; do
    [ -d "$worktree" ] || continue
    reason="$(skip_reason "$repository" "$worktree")"
    if [ -n "$reason" ]; then log "kept $worktree ($reason)"; continue; fi
    remove_worktree "$repository" "$worktree"
  done < <(list_secondary_worktrees "$repository")
  $IS_APPLY && git -C "$repository" worktree prune
}

slim_preview_copy() {
  local copy=$1 directory extension
  local name_filters=()
  for extension in "${SLIM_EXTENSIONS[@]}"; do name_filters+=(-o -iname "*.$extension"); done
  [ -e "$copy/served" ] || find "$copy" -maxdepth 4 -type d -name node_modules -print -quit | grep -q . || return
  if ! $IS_APPLY; then log "would slim $copy (source kept)"; return; fi
  rm -rf -- "$copy/served"
  for directory in "${SLIM_DIRECTORIES[@]}"; do
    find "$copy" -depth -type d -name "$directory" -prune -exec rm -rf {} + 2>/dev/null
  done
  find "$copy" -type f \( -false "${name_filters[@]}" \) -delete 2>/dev/null
  log "slimmed $copy (source kept)"
}

list_live_names() {
  git -C "$1" worktree list --porcelain | awk '/^worktree /{print substr($0,10)}' | xargs -r -d '\n' -n1 basename
  git -C "$1" for-each-ref --format='%(refname:lstrip=-1)' refs/heads refs/remotes
}

clean_preview_cache() {
  local configuration=$1 cache_directory kit_repository copy name live_names
  cache_directory="$(jq -r '.cacheDir // empty' "$configuration")"
  kit_repository="$(jq -r '.kitRepo // empty' "$configuration")"
  [ -d "$cache_directory" ] && [ -d "$kit_repository" ] || return
  live_names="$(list_live_names "$kit_repository" | sort -u)"
  for copy in "$cache_directory"/*/; do
    copy="${copy%/}"; name="$(basename "$copy")"
    is_in_use "$copy" && continue
    was_touched_recently "$copy" && continue
    if grep -qx -- "$name" "$REMOVED_LIST" || grep -qx -- "$name" <<<"$live_names"; then
      # rebuildable from a live worktree or branch, or derived from a worktree removed as merged
      if $IS_APPLY; then rm -rf -- "$copy" && log "removed preview $copy"; else log "would remove preview $copy"; fi
    else
      slim_preview_copy "$copy"
    fi
  done
}

main() {
  local repository configuration
  log "start (apply=$IS_APPLY, idle=$IDLE_DAYS days, base=${BASE_BRANCHES[*]})"
  for repository in "$PERSONAL_DIR"/*/ "$PERSONAL_DIR"/*/*/; do
    [ -d "$repository/.git" ] && clean_repository "${repository%/}"
  done
  for configuration in "$PERSONAL_DIR"/*/tools/local-preview/previews.json; do
    [ -f "$configuration" ] && clean_preview_cache "$configuration"
  done
  log "done. free on home: $(df -h --output=avail "$HOME" | tail -1 | tr -d ' ')"
}

main
