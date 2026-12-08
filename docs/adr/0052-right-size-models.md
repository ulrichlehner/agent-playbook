---
status: superseded by ADR 0061
date: 2026-12-05
supersedes: 0032
---

# The main model plans and reviews; cheaper sub-agents do the work

Superseded by [ADR 0061](0061-focus-the-playbook.md).

## Context and problem

ADR 0032 kept delegation as one soft sentence above the rules: "delegate simple work ... when your harness supports it". Agents read it as optional and did most work on the main, most expensive model. The user wants token use kept low by default.

## Considered options

1. A numbered rule with a clear split: the main model plans, decides and reviews; cheaper sub-agents search, read, edit to a plan and run checks
2. Keep the soft sentence
3. Bring back roles, a model-tier map and budgets (ADR 0006, 0007)

## Decision

Chosen option: "A numbered rule with a clear split", because it states the default and the exceptions, without the files and upkeep that ADR 0032 removed.

- Kit `AGENTS.md` rule 14: the main agent plans, decides, reviews and talks to the user. Searches, reading, edits that follow a clear plan, and check runs go to sub-agents on a cheaper model, with a short brief and a short report.
- Exceptions: one small step, or a harness without sub-agents.
- Escalation: after two failed tries, the next stronger model takes the task.
- Model names stay examples (Claude Code aliases `haiku`, `sonnet`); no tier map, no roles, no budgets.

### Consequences

- Good: fewer tokens on the expensive model; the main context stays small, so it reviews better.
- Bad: no check can prove it, because the harness picks the model. A cheap model can fail a task; escalation after two tries limits the cost.

## More information

OpenSpec change `openspec/changes/right-size-models`. Supersedes ADR 0032.
