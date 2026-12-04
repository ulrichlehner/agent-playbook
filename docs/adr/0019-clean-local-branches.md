---
status: accepted
date: 2026-12-04
---

# Keep local branches clean with one command

## Context and problem

Agents create many short branches. Stale local branches and an old `main` confuse agents and people: work starts from old code, and nobody knows which branch is still open.

## Considered options

1. `./agent tidy`: fetch with prune, return to `main` after a merge, fast-forward `main`, delete branches whose remote is gone
2. Delete branches by `git branch --merged`
3. Manual cleanup

## Decision

Chosen option: "`./agent tidy`", because squash merges make `--merged` useless (the branch commits never reach `main`), while "remote branch gone" is reliable once GitHub deletes merged branches (ADR 0018).

- Agents run it before new work and after a merge (`git-hygiene` skill, AGENTS.md rule 11).
- It never deletes a branch with unpushed commits, a branch that was never pushed, or the current branch with uncommitted changes.

### Consequences

- Good: when no feature is in progress, the clone is on an up-to-date `main` with no stale branches.
- Bad: a local branch whose remote branch was deleted by hand (without a merge) is also deleted. Do not delete remote branches by hand while work on them continues.
