---
status: accepted
date: 2026-12-04
---

# Simple for the user first

## Context and problem

Each feature added a command, a setting or a note for the user to read and act on. The user wants to think about the work, not about the tooling.

## Decision

Every feature and every message follows these rules:

1. Automate by default. Prefer a hook, a workflow or an agent rule over a command the user must remember.
2. Hide the mechanics. The user does not need to know which script, hook or tool runs.
3. Ask only for real decisions, with a recommendation. Never hand the user a manual step the agent or the installer can do safely.
4. Report outcomes, not internals. Explain how something works only when asked.

This extends ADR 0014 (protect human attention). It applies to the kit and to this repository.

### Consequences

- Good: less to learn and remember; fewer interrupts.
- Bad: more automation to keep safe. Every automatic step must be safe to repeat and must never lose user work.

## More information

Extended by [ADR 0059](0059-user-never-needs-the-docs.md): the agent also brings each step to the user, so they never need the docs.
