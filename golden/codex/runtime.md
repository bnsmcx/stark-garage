# Stark Garage for Codex

The bundled commands and roles are copied from the same canonical sources used by Claude Code and OpenCode. Read this adapter, then run the selected command. These mappings take precedence over host-specific instructions in the canonical text. Read the bundled baseline when starting a Stark Garage task, and apply existing project instructions and permissions throughout.

## Commands and roles

- Use the installed skills by name, such as $investigate. If the user types a Stark Garage /command in a Codex message, route it to that skill with the supplied arguments. These are skills discoverable with /skills. They are not new built-in slash commands.
- A command that calls another command invokes the corresponding installed skill. An instruction to use a role maps to the matching `stark-garage-<role>` custom agent. Delegate only when available and authorized. Otherwise perform the same role's work inline using the bundled role instructions. Read-only reviews stay separate from implementation and do not approve their own work.
- Use Codex tools for shell commands, edits, questions, and review. Ignore Claude-specific tool names, model aliases, memory operations, approval settings, and interactive shell UI. Use git and gh for GitHub operations.

| Canonical reference | Codex mapping |
| --- | --- |
| Project configuration in CLAUDE.md | Project AGENTS.md and its linked project docs. The bundled baseline is `baseline.md` beside this adapter. |
| `.claude/project-state.md` | `.codex/stark-garage/project-state.md` |
| `.claude/state/`, reviews, checkpoints, autopilot state | Corresponding paths under `.codex/stark-garage/` |
| `.claude/agents/extensions/` | `.codex/stark-garage/extensions/` |
| Command and agent sources | `commands/` and `roles/` beside this adapter |
| Stark Garage reference docs and templates | `agent_docs/` beside this adapter. Keep generated, project-specific docs in the project's `agent_docs/`. |

Keep generated local state out of commits and out of PR bodies unless a project explicitly tracks a reviewed subset. Never index secrets, live snapshots, ignored files, or external records by default.

## Bootstrap and indexing

- For bootstrap, scan and propose project-specific rules as in the canonical command. Preserve existing AGENTS.md content. Place any approved additions inside a clearly identified Stark Garage section, or below the bootstrap marker in a fresh installation. Keep Claude permissions, hooks, MCP settings, and agent extensions untouched. Explicitly report any Codex integration follow-ups.
- For setup-release and wiggum, run `bash .agents/stark-garage/state-status.sh` from the active checkout before relying on the index. On missing or stale state, perform the indexer workflow before planning a release. For a dirty checkout, review the changed source directly and report limits of the committed baseline. Also examine the drift log, recorded project version, and any unverified detail files. Refresh after meaningful changes and verify the written state before reporting it current.
- Follow the indexer crawl and preserve project-specific notes and unresolved drift. Record `last_indexed` (UTC), `git_branch` (or HEAD when detached), `git_commit` (full commit SHA), and `api_version` (project version or unknown). Write the master index and relevant detail files only in the current checkout. A targeted crawl does not certify the whole repository at a new commit. The verify mode reports drift without editing.

## Repository operations

Use the canonical issue format and dependency syntax, validate references and cycles, and keep the epics, milestones, branch plan and release evidence linked. Use the existing project approval, review and CI gates. Setup-release, wiggum, review-pr and update workflows inherit the user's authorization for GitHub writes, branch mutations and posting. A command invocation alone does not authorize a merge, deploy, or destructive action contrary to repository rules. Keep review findings independently checkable and show the exact checked commit.

For update-claude and improve-golden-set, inspect and preserve project customization. Regenerate Codex entrypoints from the canonical golden set after approved source changes. Stay within the selected harness and leave other harness configurations alone.
