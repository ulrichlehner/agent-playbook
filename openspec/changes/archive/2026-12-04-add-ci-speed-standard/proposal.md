## Why

CI gets slower in small steps that nobody notices, and nothing in the playbook watched CI times. The user wants pipelines that stay fast: run only what is needed, cache, and watch and fix slowdowns over time (ADR 0045).

## What Changes

- New kit skill `ci-speed` with `ci-time.sh` (CI time watch, any language) and `ci-lint.sh` (stale runs cancelled, job timeouts).
- `due.sh` lists slow CI with the other due maintenance; session start offers "Fix now" and "Later".
- Kit rule 16, migration 0011, ADR 0045, eval task 06, README.
- This repo and the kit workflows: a timeout on every job.

## Impact

- New capability: `ci-speed`. Changed: `maintenance` (slow CI is due maintenance). Kit: `AGENTS.md`, `.agents/skills/ci-speed/`, `.agents/skills/maintain/`, `session-start.sh`, workflows, migration 0011.
