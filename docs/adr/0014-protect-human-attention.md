---
status: accepted
date: 2026-12-04
---

# Protect human attention: one live status, minimal interrupts

## Context and problem

In fast agent cycles the user is overloaded with messages and loses situational awareness.

## Considered options

1. One live `.agents/STATUS.md`; only Act and Decide items reach the user; interrupt only for crucial items
2. Send every update to the user
3. Daily digest only

## Decision

Chosen option: "One live `.agents/STATUS.md`; only Act and Decide items reach the user; interrupt only for crucial items", because the user always has one place with the full picture, and messages carry only what needs them.

### Consequences

- Good: less overload, better overview, faster decisions.
- Bad: the orchestrator must keep STATUS.md current (the `status` skill).
