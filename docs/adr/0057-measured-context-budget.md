---
status: accepted
date: 2026-12-06
---

# Measured context budget for what the playbook loads

## Context and problem

Every adopting project pays for the playbook in every session, before the agent does any work. ADR 0003 limited one part: 60 lines of `AGENTS.md`. The skill list, the session-start text and the skill read for every reply had no limit, and nobody measured them. On v0.38.0 they came to about 5,300 tokens.

The skill list matters most. Claude Code gives it about 1 % of the context window and drops descriptions when it overflows ([skills docs](https://code.claude.com/docs/en/skills.md)). The playbook alone filled about 95 % of that, so projects with their own skills lost descriptions.

## Considered options

1. Measure each loaded part in CI, with budgets, a committed baseline and a reason for growth
2. Line limits per file only
3. Exact counts from a tokenizer API

## Decision

Chosen option: "Measure each loaded part in CI", because it covers every part, needs no secret (ADR 0025) and keeps itself current.

- `scripts/footprint.sh` estimates tokens as bytes / 4 for: the playbook block, the skill list, the session-start text (all branches), the `communicate` skill and each skill body.
- `docs/footprint.md` holds the numbers. CI fails when it is stale or a part is over budget, so its git history is the trend.
- A PR that grows the total needs `Footprint: +N - <reason>` in its body, like the `Migration:` line.
- Guide skills are listed only when the project adopts the guide (ADR 0047).
- The weekly self-update runs a lean review for what scripts cannot see: contradictions, unclear or stale rules, and trims.
- Drift checks in `scripts/check.sh`: dead references, unnamed skills, finished OpenSpec changes not archived, repeated sentences.

### Consequences

- Good: the cost of each rule is visible in its PR; growth needs a reason; descriptions fit the harness budget.
- Bad: bytes / 4 is an estimate, off by up to about 20 %. Budgets keep headroom for it.
- Bad: an agent cannot load a guide skill before adoption; the `guides` skill reads `guide.md` directly to set it up.

## More information

Extends [ADR 0003](0003-minimal-always-loaded-context.md); the 60-line limit stays.
