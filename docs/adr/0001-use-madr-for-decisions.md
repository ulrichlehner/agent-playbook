---
status: accepted
date: 2026-12-04
---

# Record decisions as MADR 4.0

## Context and problem

Decisions about the playbook and about projects that use it get lost in chat. Agents and people need one format that is short, plain Markdown and well known.

## Considered options

1. MADR 4.0 (minimal template)
2. Nygard ADR format
3. No ADRs, decisions in PR descriptions

## Decision

Chosen option: "MADR 4.0 (minimal template)", because mADR is the most used Markdown ADR format, has a minimal variant, and keeps options and consequences explicit.

### Consequences

- Good: one known format, easy for agents to write and read.
- Bad: one more file per decision.

## More information

[MADR](https://github.com/adr/madr)
