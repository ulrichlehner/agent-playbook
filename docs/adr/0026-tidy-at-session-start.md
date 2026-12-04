---
status: accepted
date: 2026-12-04
---

# Tidy local branches automatically at session start

## Context and problem

`./agent tidy` (ADR 0019) works only when someone remembers to run it. Stale branches and an old `main` then cause work on outdated code.

## Considered options

1. Run tidy at session start: a Claude Code SessionStart hook, plus an `AGENTS.md` rule for other harnesses
2. A git `post-merge` hook
3. Keep it manual

## Decision

Chosen option: "Run tidy at session start", because that is when it matters: before new work. Claude Code supports a SessionStart hook; an `AGENTS.md` rule covers Codex and opencode. A git hook is not versioned, must be installed per clone, and would switch branches in the middle of a pull.

Safety: tidy never touches uncommitted changes, and deletes a branch only if its local tip equals the remote tip it saw before the prune, so unpushed commits are never lost. `--quiet` prints only what changed. It needs only git, not the container.

The installer creates `.claude/settings.json`, or merges the hook into an existing one (with jq; without jq it leaves a `.playbook-new` copy for the agent to merge).

### Consequences

- Good: local state matches the remote at the start of every session, with no command to remember.
- Bad: one `git fetch` per session start.
