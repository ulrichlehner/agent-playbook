---
status: accepted
date: 2026-12-04
---

# Keep always-loaded context minimal

## Context and problem

Instruction files are loaded into every session. A 2026 study found that long or LLM-generated context files lower task success and raise cost; short human-written files help a little.

## Considered options

1. Short AGENTS.md (max 60 lines) plus on-demand skills
2. Long, complete AGENTS.md
3. No AGENTS.md

## Decision

Chosen option: "Short AGENTS.md (max 60 lines) plus on-demand skills", because short files keep the benefit and avoid the cost. Skills load only when the task needs them.

### Consequences

- Good: lower token cost per session, fewer conflicting instructions.
- Bad: agents must find and load skills; descriptions must be precise.
- CI enforces the line budget (`scripts/check.sh`).

## More information

[Evaluating AGENTS.md (arXiv 2602.11988)](https://arxiv.org/abs/2602.11988)
