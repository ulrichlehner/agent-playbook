---
status: superseded by ADR 0061
date: 2026-12-04
---

# Migrations bring projects to changed standards

Superseded by [ADR 0061](0061-focus-the-playbook.md).

## Context and problem

An update replaces playbook files, but a new standard also needs changes to the project's own content. Example: the docs standard (ADR 0029) needs each README rewritten. Adopted projects must reach the standard at adoption and after every later update, with no work for the user (ADR 0027).

## Considered options

1. Numbered migration files for agents, like database migrations
2. Release notes only
3. Rewrite project content in the installer

## Decision

Chosen option: "Numbered migration files", because only an agent can rewrite prose and specs, and a fixed order makes every project reach the same state.

- Each changed standard ships `kit/.agents/migrations/NNNN-name.md`: what to change, and a `check` command.
- `.agents/playbook.lock` records the last applied migration (`migrated NNNN`). Updates keep the line. A new install has none, so adoption applies all migrations.
- At session start, the agent applies pending migrations in their own PR (`migrate` skill). The update PR lists them.
- `playbook-check` runs the check of every applied migration on each PR. A check is enforced only after its migration ran, so an update never breaks CI.
- In this repo, CI fails when a PR changes a standard without a migration, unless the PR body says `Migration: none - <reason>`.

### Consequences

- Good: projects follow new standards without the user asking, and stay there.
- Bad: migrations are agent instructions, so results vary; the check limits that.
