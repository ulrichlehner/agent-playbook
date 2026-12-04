## Why

The playbook said "prove done with checks" but not which tests to write, when, or where they run. Adopted projects need one testing standard for agents (ADR 0041).

## What Changes

- New kit skill `testing`: unit, integration and end-to-end levels; tests with each change; test first for bug fixes; dev container only; same commands in AGENTS.md, editors and CI.
- Kit rule 5 points to it. `verify` reads the `## Tests` section. `spec-flow` writes a test per scenario in Apply.
- Migration 0008 sets up the `## Tests` section, editor test tasks and a CI test job in adopted projects.
- Eval task 03 checks test-first bug fixes.

## Impact

- New capability: `testing`. Kit: `AGENTS.md`, `.agents/skills/testing/`, `verify`, `spec-flow`, migration 0008. README, ADR 0041.
