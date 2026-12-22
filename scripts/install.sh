#!/usr/bin/env bash
# Install the pd-* skills into one or more agent runtimes.
#
#   scripts/install.sh                          # symlink into ~/.claude/skills and ~/.agents/skills
#   scripts/install.sh claude                   # only this runtime
#   scripts/install.sh --copy agents            # copy instead of symlink
#   scripts/install.sh --dir ./.claude/skills   # a custom (e.g. project-level) skills dir
#   scripts/install.sh --uninstall              # remove only what this script installed
#
# Runtimes:  claude      → ~/.claude/skills
#            agents      → ~/.agents/skills  (shared: Codex, Antigravity, Gemini CLI, Cursor)
#            antigravity → ~/.gemini/config/skills  (only for the standalone Antigravity IDE)
#            codex, gemini → ~/.codex/skills, ~/.gemini/skills  (older locations, only if you ask)
#
# With no runtime named, it installs into claude and agents, and removes its own older installs from
# ~/.codex/skills and ~/.gemini/skills: those tools read ~/.agents/skills now, and a second copy can show up
# as a duplicate or hide the current one.
#
# Symlinks are the default: edit the repo once and every runtime sees the change.
# Anything already at a skill's path that this script didn't install (a folder, a copy, a link to
# somewhere else) is moved to $PD_BACKUP_DIR (default ~/.pd-design-team-backups), never deleted. Backups
# live outside the skills dir so runtimes don't load them as duplicate skills.
# Works with macOS's default bash 3.2.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
SRC="$REPO/skills"
BACKUP_ROOT="${PD_BACKUP_DIR:-$HOME/.pd-design-team-backups}"
MARKER=".pd-design-team"
MODE=link
UNINSTALL=0
TARGETS=()

runtime_dir() {
  case "$1" in
    claude) echo "$HOME/.claude/skills" ;;
    codex)  echo "$HOME/.codex/skills" ;;
    agents) echo "$HOME/.agents/skills" ;;
    gemini) echo "$HOME/.gemini/skills" ;;
    antigravity) echo "$HOME/.gemini/config/skills" ;;
  esac
}

# True when $1 is something this script installed from this repo: a symlink to the matching skill
# folder, or a copy carrying our marker file. Only these are ever deleted. Paths are compared with -ef
# (same file on disk) because macOS disks usually ignore case.
owned() {
  local path="$1" name="$2" marker
  if [[ -L "$path" ]]; then
    [[ "$path" -ef "$SRC/$name" || "$(readlink "$path")" == "$SRC/$name" ]]
  else
    [[ -f "$path/$MARKER" ]] || return 1
    marker="$(cat "$path/$MARKER")"
    [[ "$marker" == "$REPO" || "$marker" -ef "$REPO" ]]
  fi
}

# True when $1 looks like our install from a checkout that has since been moved or renamed. That is a guess,
# so these are moved to the backup folder, never deleted.
stale() {
  local path="$1" name="$2"
  [[ -d "$SRC/$name" ]] || return 1
  if [[ -L "$path" ]]; then
    [[ ! -e "$path" && "$(readlink "$path")" == */skills/"$name" ]]
  else
    [[ -f "$path/$MARKER" && ! -d "$(cat "$path/$MARKER")" ]]
  fi
}

# True when $1 is this repo or inside it. $1 may not exist yet.
inside_repo() {
  local p="$1"
  while [[ "$p" != / && "$p" != . ]]; do
    [[ "$p" -ef "$REPO" ]] && return 0
    p="$(dirname "$p")"
  done
  return 1
}

# Canonical absolute path of a directory that may not exist yet.
canonical() {
  local p="$1" suffix=""
  while [[ ! -d "$p" ]]; do suffix="/$(basename "$p")$suffix"; p="$(dirname "$p")"; done
  echo "$(cd "$p" && pwd -P)$suffix"
}

backup() {
  local path="$1" label="$2" dest
  dest="$BACKUP_ROOT/$label/$STAMP"
  mkdir -p "$dest"
  mv "$path" "$dest/"
  echo "  moved existing $path → $dest/"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --copy) MODE=copy ;;
    --uninstall) UNINSTALL=1 ;;
    --dir)
      [[ $# -ge 2 && -n "$2" && "$2" != -* ]] || { echo "--dir needs a path" >&2; exit 2; }
      shift; TARGETS+=("dir:$1") ;;
    -h|--help) awk 'NR>1 && /^#/ {print; next} NR>1 {exit}' "$0"; exit 0 ;;
    claude|codex|agents|gemini|antigravity) TARGETS+=("$1") ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
  shift
done

RETIRED=(); INSTALLED=()
if [[ ${#TARGETS[@]} -eq 0 ]]; then
  if [[ $UNINSTALL -eq 1 ]]; then
    TARGETS=(claude agents codex gemini antigravity)
  else
    if [[ -d "$HOME/.claude" ]]; then TARGETS+=(claude); fi
    for d in .agents .codex .gemini .cursor; do
      if [[ -d "$HOME/$d" ]]; then TARGETS+=(agents); RETIRED=(codex gemini); break; fi
    done
  fi
fi
if [[ ${#TARGETS[@]} -eq 0 ]]; then
  echo "No agent runtimes found. Pass one explicitly or use --dir." >&2
  exit 1
fi

STAMP="$(date +%Y%m%d-%H%M%S)"
for target in "${TARGETS[@]}"; do
  if [[ "$target" == dir:* ]]; then
    dest="${target#dir:}"; label="custom-$(echo "$dest" | tr '/' '_')"
  else
    dest="$(runtime_dir "$target")"; label="$target"
  fi
  dest="$(canonical "$dest")"
  if inside_repo "$dest"; then echo "refusing to install into this repository ($dest)" >&2; exit 2; fi
  [[ $UNINSTALL -eq 1 && ! -d "$dest" ]] && { echo "$dest: nothing installed"; continue; }
  mkdir -p "$dest"
  dest="$(cd "$dest" && pwd -P)"   # check again now that every part of the path exists ("missing/../x")
  if inside_repo "$dest"; then echo "refusing to install into this repository ($dest)" >&2; exit 2; fi
  INSTALLED+=("$dest")
  done_count=0; skipped=0
  # Drop our own entries for skills this repo no longer ships.
  for path in "$dest"/pd-*; do
    name="$(basename "$path")"
    if [[ ! -d "$SRC/$name" ]] && owned "$path" "$name"; then
      rm -rf "$path"; echo "  removed $path (no longer part of this repo)"
    fi
  done
  for skill in "$SRC"/pd-*/; do
    name="$(basename "$skill")"
    path="$dest/$name"
    if [[ $UNINSTALL -eq 1 ]]; then
      if [[ -e "$path" || -L "$path" ]]; then
        if owned "$path" "$name"; then rm -rf "$path"; done_count=$((done_count+1))
        elif stale "$path" "$name"; then backup "$path" "$label"; done_count=$((done_count+1))
        else echo "  left $path alone (not installed by this script)"; skipped=$((skipped+1)); fi
      fi
      continue
    fi
    if [[ -e "$path" || -L "$path" ]]; then
      if owned "$path" "$name"; then rm -rf "$path"; else backup "$path" "$label"; fi
    fi
    if [[ $MODE == link ]]; then
      ln -s "$SRC/$name" "$path"
    else
      cp -R "$SRC/$name" "$path"
      cp "$REPO/LICENSE" "$path/LICENSE"
      echo "$REPO" > "$path/$MARKER"
    fi
    done_count=$((done_count+1))
  done
  if [[ $UNINSTALL -eq 1 ]]; then
    echo "$dest: removed $done_count skills, left $skipped untouched"
  else
    if [[ $MODE == link ]]; then verb=linked; else verb=copied; fi; echo "$dest: $verb $done_count skills"
  fi
done

# Runs after the installs above succeeded, so no runtime is left without the skills.
for rt in ${RETIRED[@]+"${RETIRED[@]}"}; do
  dest="$(runtime_dir "$rt")"; removed=0
  [[ -d "$dest" ]] || continue
  dest="$(canonical "$dest")"
  # An older location can be a link to a folder we just installed into.
  for done_dir in "${INSTALLED[@]}"; do [[ "$dest" -ef "$done_dir" ]] && continue 2; done
  for path in "$dest"/pd-*; do
    name="$(basename "$path")"
    if owned "$path" "$name"; then rm -rf "$path"; removed=$((removed+1))
    elif stale "$path" "$name"; then backup "$path" "$rt"; removed=$((removed+1)); fi
  done
  if [[ $removed -gt 0 ]]; then echo "$dest: removed $removed older installs (now read from ~/.agents/skills)"; fi
done
