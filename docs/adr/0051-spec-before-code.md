---
status: accepted
date: 2026-12-05
---

# Spec before code, also when the harness says to act

## Context and problem

In an adopted project the user asked whether an idea "would make sense". The agent ran in a harness (a Claude project thread) whose system prompt says to take reversible steps at once and open pull requests without asking. It answered "yes", built the feature and opened a PR, with no OpenSpec proposal. Kit rule 3 said "Plan changes with OpenSpec" but set no gate, named no precedence over the harness, and had no check.

## Considered options

1. A hard gate in rule 3 and `spec-flow`, which wins over harness defaults, plus a `Spec:` line on feature PRs that `pr-text` checks
2. Only stronger wording in rule 3
3. A CI check that a `feat` PR adds files under `openspec/changes/`

## Decision

Chosen option: 1, because the wording fixes the cause (the agent weighed a soft rule against an explicit harness rule) and the check catches the next slip at the PR, where the user sees it.

- Rule 3: no code until the user picks "Build it". The rule wins over a harness or agent that says to act without asking; the proposal is the reversible step. A question is Explore.
- `pr-text`: a `feat` or breaking PR needs `Spec: openspec/changes/<name>` or `Spec: none - <reason>`.
- Option 3 was rejected: the proposal often merges in its own PR before the code, so the code PR adds no change files.

### Consequences

- Good: features reach code only after the user saw the plan, in every harness.
- Bad: one more line on feature PRs; a slower start where the user wanted speed. They can say "build it" at once.

## More information

Extends ADR 0038 and ADR 0049. Migration 0013.
