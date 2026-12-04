## Why

Dependabot keeps routine versions current, but major versions, runtime and framework upgrades, deprecations, failed update PRs and some security alerts need real work. That work waits for the user, and agents can do it (ADR 0044).

## What Changes

- New kit skill `maintain` with `due.sh` (security alerts and end of life, any language).
- Session start lists due maintenance and open Dependabot PRs as upgrade work for the agent.
- Kit rule 15, a "Where things are" row, glossary terms "upgrade" and "migration". Migration 0010 writes the `## Stack` section.
- Eval task 05, ADR 0044, README.

## Impact

- New capability: `maintenance`. Kit: `AGENTS.md`, `.agents/skills/maintain/`, `session-start.sh`, glossary, migration 0010.
