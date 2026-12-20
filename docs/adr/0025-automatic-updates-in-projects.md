---
status: accepted, trigger superseded by ADR 0064
date: 2026-12-04
---

# Update projects automatically when they are in use

## Context and problem

Projects that use the playbook fall behind when it changes. Running the installer by hand is easy to forget. Updates must arrive without setup and must never change a project without review. A project nobody works on needs no updates, so a schedule wastes runs and PRs.

## Considered options

1. Check when the project is in use: an agent rule at session start, and a workflow on push to the default branch
2. A weekly scheduled workflow
3. Harness hooks at session start
4. Renovate or Dependabot tracking `.agents/playbook.lock`

## Decision

Chosen option: "Check when the project is in use", because idle projects get no runs and no PRs, and it needs no setup. Hooks differ per harness; an `AGENTS.md` rule works in all of them. Renovate needs an app and a custom manager for a lock file it does not know; Dependabot cannot track it at all.

- Agent rule: at session start, at most once a day (date in `.git/agent-playbook-checked`, never committed), the agent compares the lock version with the latest release and offers the update in one line.
- `playbook-update` runs on push to the default branch (and by hand). When the latest release is newer than `.agents/playbook.lock`, it runs that release's installer and opens or updates one PR (`peter-evans/create-pull-request`, pinned) with the release notes.
- The installer never overwrites project changes. `.playbook-new` copies are merged by Claude when a Claude secret exists; otherwise the PR lists them under "Needs you".
- The Actions token may not change workflow files, so the installer skips them (`--skip-workflows`) and the PR lists them.
- The installer keeps the harness choice in the lock file, so an update does not add harnesses.
- The PR has no dependencies; it follows the normal merge rules (ADR 0023).

### Consequences

- Good: zero config; one reviewable PR per release; nothing runs for idle projects.
- Bad: checks do not start on PRs opened by GitHub Actions. The PR says so; the admin bypass (ADR 0018) or a push starts them.
- Bad: workflow files need one manual installer run when they change.
