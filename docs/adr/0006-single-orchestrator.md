---
status: superseded by ADR 0032
date: 2026-12-04
---

# One orchestrator talks to the user

## Context and problem

With many agents, the user gets messages from many sources and loses the overview.

## Considered options

1. One orchestrator; scouts, workers and reviewers report only to it
2. Every agent reports to the user

## Decision

Chosen option: "One orchestrator; scouts, workers and reviewers report only to it", because one voice gives the user one place to read and one place to answer.

### Consequences

- Good: less noise, consistent style, one place for decisions.
- Bad: the orchestrator is a bottleneck; its context must stay small (it reads reports, not transcripts).
