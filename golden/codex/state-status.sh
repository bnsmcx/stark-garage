#!/usr/bin/env bash
set -euo pipefail

root=$(git rev-parse --show-toplevel)
state="$root/.codex/stark-garage/project-state.md"

if [[ ! -f "$state" ]]; then
  printf 'missing: %s\n' "$state"
  exit 1
fi

head=$(git -C "$root" rev-parse HEAD)
branch=$(git -C "$root" rev-parse --abbrev-ref HEAD)
indexed_head=$(sed -n -e 's/\r$//' -e 's/^git_commit: //p' "$state")
indexed_branch=$(sed -n -e 's/\r$//' -e 's/^git_branch: //p' "$state")

if [[ "$indexed_head" != "$head" || "$indexed_branch" != "$branch" ]]; then
  printf 'stale: expected %s at %s\n' "$branch" "$head"
  exit 1
fi

changes=$(git -C "$root" status --porcelain --untracked-files=all -- . ':(exclude).codex/stark-garage/**')
if [[ -n "$changes" ]]; then
  printf 'dirty: index matches %s; working-tree changes require direct review\n' "$head"
  exit 2
fi

printf 'fresh: %s at %s\n' "$branch" "$head"
