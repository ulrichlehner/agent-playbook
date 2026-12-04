---
status: superseded by ADR 0028
date: 2026-12-04
---

# Installer never overwrites user changes

## Context and problem

The playbook must apply to existing projects that already have AGENTS.md, CLAUDE.md or skills.

## Considered options

1. Copy if missing, update if unchanged (lock file with checksums), else write `.playbook-new`
2. Overwrite
3. Refuse if files exist

## Decision

Chosen option: "Copy if missing, update if unchanged (lock file with checksums), else write `.playbook-new`", because users keep their edits and still get updates.

### Consequences

- Good: safe on existing projects; re-run is the update.
- Bad: conflicts need a manual merge.
