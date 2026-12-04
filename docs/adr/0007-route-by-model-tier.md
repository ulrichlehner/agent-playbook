---
status: superseded by ADR 0032
date: 2026-12-04
---

# Route work by model tier, not model name

## Context and problem

Model names change every few months. Cheap models do most work well; strong models are needed for planning and review.

## Considered options

1. Roles name a tier (strong, mid, fast); `.agents/models.yaml` maps tiers per harness
2. Model names in each role file
3. One model for everything

## Decision

Chosen option: "Roles name a tier (strong, mid, fast); `.agents/models.yaml` maps tiers per harness", because a tier map changes in one file. Claude aliases (`opus`, `sonnet`, `haiku`) always point to the newest model. OpenRouter is an optional route for opencode, set by one env var.

### Consequences

- Good: cheap by default, one file to update.
- Bad: tier choice is a heuristic; escalation after two failed checks corrects it.
