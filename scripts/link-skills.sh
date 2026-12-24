#!/usr/bin/env bash
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
DESTS="${SKILLS_DEST:-$HOME/.claude/skills:$HOME/.agents/skills}"

IFS=: read -r -a dests <<< "$DESTS"

for dest in "${dests[@]}"; do
  mkdir -p "$dest"

  for src in "$REPO"/skills/*/; do
    src="${src%/}"
    [ -f "$src/SKILL.md" ] || continue
    name="$(basename "$src")"
    target="$dest/$name"

    if [ -e "$target" ] && [ ! -L "$target" ]; then
      echo "skip $name: $target is a real directory, back it up and remove it first" >&2
      continue
    fi

    ln -sfn "$src" "$target"
    echo "linked $target -> $src"
  done
done
