---
status: accepted
date: 2026-12-04
---

# The playbook repo follows its own playbook

## Context and problem

The repo told agents to read `kit/AGENTS.md`, but did not install the kit. Its own docs and checks could drift from what it asks of other projects.

## Considered options

1. Install `kit/` into the repo, and fail CI on drift
2. Link the repo's files to `kit/`
3. Keep the rules in prose

## Decision

Chosen option: "Install and fail on drift", because the repo then gets exactly what projects get: the `AGENTS.md` block, skills, workflows, migrations and checks.

- `kit/` stays the only source. The installed copies are never edited.
- `scripts/check.sh` installs the kit into a copy of the repo and fails if anything changes (the version line may lag).
- The repo applies its own migrations. The update workflow does nothing here.

### Consequences

- Good: every rule is tested on the playbook first, and the repo is as simple to work in as an adopted project.
- Bad: each kit change also changes the installed copy, so diffs are larger.
