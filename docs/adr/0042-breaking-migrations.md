---
status: superseded by ADR 0061
date: 2026-12-04
---

# Breaking migrations: never silent, previewed, and a major release

Superseded by [ADR 0061](0061-focus-the-playbook.md).

Refines [ADR 0030](0030-migrations-for-changed-standards.md).

## Context and problem

Some new standards change what users of an adopted project see or do: a new UX pattern changes a screen, a new required check blocks merges. Applied like any other migration, such a change could surprise the project's users. The user must understand it and choose when it happens.

## Considered options

1. Mark breaking migrations; the agent explains, previews and asks; a major playbook release
2. Treat all migrations the same
3. Let projects opt out of a breaking migration for good

## Decision

Chosen option 1. Option 3 was rejected: the playbook stays the standard in adopted projects. "Later" defers a migration as long as needed, with a reminder each session.

- A migration that changes what users notice has `breaking: <impact>` in its front matter. `check.sh` requires the impact line.
- Session start and `./agent version` mark it. The agent explains the impact, shows a preview, and offers "Preview first", "Apply now", "Later". It applies each breaking migration alone, in its own PR, and tracks it in "Needs you" until merged.
- A playbook PR that adds a breaking migration needs `!` in its title, so the release is a major version (SemVer). `check-migration.sh` checks this.

### Consequences

- Good: no surprise for the project's users; the user picks the moment.
- Bad: a deferred breaking migration holds back the migrations after it, because they apply in order. The reminder keeps this visible.
