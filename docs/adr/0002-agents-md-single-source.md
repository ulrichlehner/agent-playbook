---
status: accepted
date: 2026-12-04
---

# AGENTS.md is the single instruction file

## Context and problem

Each harness has its own instruction file (CLAUDE.md, AGENTS.md, others). Copies drift apart.

## Considered options

1. AGENTS.md as source, harness files only point to it
2. One file per harness, kept in sync by a script
3. Only CLAUDE.md

## Decision

Chosen option: "AGENTS.md as source, harness files only point to it", because aGENTS.md is read natively by Codex, opencode and most other harnesses. Claude Code imports it with one line: `@AGENTS.md`.

### Consequences

- Good: one place to edit, no drift.
- Bad: harness-specific features need a separate, small file.

## More information

[AGENTS.md](https://agents.md)
