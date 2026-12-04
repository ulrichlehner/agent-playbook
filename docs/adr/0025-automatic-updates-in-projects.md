---
status: accepted
date: 2026-12-04
---

# Update projects automatically through a weekly PR

## Context and problem

Projects that use the playbook fall behind when it changes. Running the installer by hand is easy to forget. Updates must arrive without setup and must never change a project without review.

## Considered options

1. A workflow installed with the kit that opens a PR for each new release
2. Renovate or Dependabot tracking `.agents/playbook.lock`
3. Manual updates

## Decision

Chosen option: "A workflow installed with the kit", because it needs no setup and no extra app. Renovate needs an app and a custom manager for a lock file it does not know; Dependabot cannot track it at all.

- `playbook-update` runs weekly. When the latest release is newer than `.agents/playbook.lock`, it runs that release's installer and opens or updates one PR (`peter-evans/create-pull-request`, pinned) with the release notes.
- The installer never overwrites project changes. `.playbook-new` copies are merged by Claude when a Claude secret exists; otherwise the PR lists them under "Needs you".
- The Actions token may not change workflow files, so the installer skips them (`--skip-workflows`) and the PR lists them.
- The installer keeps the harness choice in the lock file, so an update does not add harnesses.
- The PR has no dependencies; it follows the normal merge rules (ADR 0023).

### Consequences

- Good: zero config; one reviewable PR per release.
- Bad: checks do not start on PRs opened by GitHub Actions. The PR says so; the admin bypass (ADR 0018) or a push starts them.
- Bad: workflow files need one manual installer run when they change.
