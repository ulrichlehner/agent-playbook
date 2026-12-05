---
status: superseded by ADR 0052
date: 2026-12-04
supersedes: 0006, 0007
---

# Delegate in one rule; no roles, tiers or budgets

## Context and problem

The playbook defined sub-agent roles (scout, worker, reviewer), a model tier map per harness, an `orchestrate` skill and token budgets in `STATUS.md`. The scope is how to work with agents, not fleet management (ADR 0022). Harnesses already run sub-agents and track usage, so this was extra machinery to learn and keep current.

## Considered options

1. One delegation rule in `AGENTS.md`; drop roles, tiers, `orchestrate` and budgets
2. Keep roles, drop only budgets
3. Keep everything

## Decision

Chosen option: "One delegation rule", because it keeps the useful habit (cheap sub-agents for simple work, short reports) and drops what the harness already does.

- `AGENTS.md`: "Delegate simple work (search, small edits, checks) to sub-agents on cheaper models when your harness supports it, and keep their reports short."
- The installer removes playbook files the kit no longer has, for example the generated role files.
- Migration 0002 removes `.agents/models.yaml` and the budget column in adopted projects.
- The `./agent` launcher stays.

### Consequences

- Good: less to read and maintain; no model IDs to keep current.
- Bad: model choice per task is left to the harness and the agent.
