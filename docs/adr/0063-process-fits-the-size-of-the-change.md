---
status: accepted
date: 2026-12-11
---

# The process fits the size of the change

## Context and problem

Every behaviour change went through a proposal and a "Build it" gate, however small. A flag or a changed label then cost the user two answers and often two merges: one for the plan or the code, one for the archived change. The eval baseline shows that the flow earns its place on features and ports, at two to four times the tokens. Nothing shows that it pays for a change of twenty lines.

## Considered options

1. Three sizes: a fix, a small change that is built at once, and a change with the gate; one PR per change
2. Keep one flow for every behaviour change
3. Let the agent decide freely when to plan

## Decision

Chosen option: 1, because the cost of the process should follow the risk of the change, and limits that can be checked keep the lane from growing.

- A small change meets all limits: the user named exactly what they want; about 100 changed lines or less; no new dependency; no change to stored data, security or money; nothing that callers of a public interface must change; a revert undoes it. A port, rewrite or migration is never small. The agent says in one line that it builds it, and the PR carries `Spec: none - small change: <what>`.
- Anything else, and every unsure case, keeps the proposal and the gate.
- One PR holds the proposal, the code and the archived change, so the user merges once. A plan PR comes first only when the user wants to review the plan in writing or the build takes days.
- Option 3 was rejected: without limits, the harness's "act now" wins again.

### Consequences

- Good: small requests end with one answer and one merge.
- Bad: the size is the agent's call; a wrong call shows at the PR, where the `Spec:` line names it.

## More information

Changes the gate of ADR 0051 for small changes; the gate itself stays. Eval task 01 covers the lane, task 12 the gate.
