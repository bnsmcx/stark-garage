#!/usr/bin/env bash
set -euo pipefail

golden=$(cd "$(dirname "$0")/.." && pwd)
temp_root=$(cd "${TMPDIR:-/tmp}" && pwd -P)
scratch=$(mktemp -d "$temp_root/stark-garage-codex.XXXXXX")
case "$scratch" in
  "$temp_root"/stark-garage-codex.*) trap 'rm -rf -- "$scratch"' EXIT ;;
  *) printf 'Unexpected test directory: %s\n' "$scratch" >&2; exit 1 ;;
esac
target="$scratch/project with spaces"
mkdir "$target"
bash "$golden/deploy.sh" --codex "$target"

for source in "$golden/.claude/commands/"*.md; do
  name=$(basename "$source" .md)
  cmp "$source" "$target/.agents/stark-garage/commands/$name.md"
  grep -Fxq "name: $name" "$target/.agents/skills/$name/SKILL.md"
  grep -Fq ".agents/stark-garage/commands/$name.md" "$target/.agents/skills/$name/SKILL.md"
done
for source in "$golden/.claude/agents/"*.md; do
  name=$(basename "$source" .md)
  cmp "$source" "$target/.agents/stark-garage/roles/$name.md"
  grep -Fxq "name = \"stark-garage-$name\"" "$target/.codex/agents/stark-garage-$name.toml"
done
test -f "$target/.agents/skills/index-project/SKILL.md"
test -f "$target/.agents/skills/browser-automation/SKILL.md"
test -f "$target/AGENTS.md"
test ! -e "$target/CLAUDE.md"
test ! -e "$target/.claude"
test ! -e "$target/.opencode"
test ! -e "$target/.mcp.json"

printf 'Project-specific rules\n' > "$target/AGENTS.md"
printf 'Local investigate skill\n' > "$target/.agents/skills/investigate/SKILL.md"
printf 'Local indexer agent\n' > "$target/.codex/agents/stark-garage-indexer.toml"
bash "$golden/deploy.sh" --codex "$target"
grep -Fxq 'Project-specific rules' "$target/AGENTS.md"
grep -Fxq 'Local investigate skill' "$target/.agents/skills/investigate/SKILL.md"
grep -Fxq 'Local indexer agent' "$target/.codex/agents/stark-garage-indexer.toml"

cd "$target"
git init -q -b main
git -c user.name=Test -c user.email=test@example.invalid add .
git -c user.name=Test -c user.email=test@example.invalid commit -qm initial
check_state() {
  local code=0 result
  result=$(bash .agents/stark-garage/state-status.sh) || code=$?
  [[ "$code" == "$1" && "$result" == "$2:"* ]]
}
check_state 1 missing
printf 'git_commit: %s\ngit_branch: main\n' "$(git rev-parse HEAD)" > .codex/stark-garage/project-state.md
check_state 0 fresh
printf 'changed\n' >> AGENTS.md
check_state 2 dirty
git -c user.name=Test -c user.email=test@example.invalid commit -qam change
check_state 1 stale

printf 'Codex deployment, preservation and index-state tests passed\n'
