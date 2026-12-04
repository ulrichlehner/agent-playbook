---
status: accepted
date: 2026-12-04
---

# Prove done with checks; enforce rules with tools

## Context and problem

Agents report success without evidence. Rules in prose are followed less reliably than checks.

## Considered options

1. Every done report lists the checks it ran; repeated rules become checks
2. Trust agent reports

## Decision

Chosen option: "Every done report lists the checks it ran; repeated rules become checks", because a check is deterministic and cheap. It also removes lines from AGENTS.md.

### Consequences

- Good: fewer false 'done' reports, shorter instructions.
- Bad: projects without tests get less value until they add some.
