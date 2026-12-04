---
status: accepted
date: 2026-12-04
---

# Write docs for a reader with limited memory

## Context and problem

Many project READMEs and docs grow long and complex. Readers cannot keep many facts in mind, so long docs go unread. The playbook already keeps messages short (ADR 0008, 0014); docs need the same standard.

## Considered options

1. A `write-docs` skill with checkable limits and a small check script
2. Vale or a markdown linter
3. Guidance only

## Decision

Chosen option: "A skill with checkable limits", because two limits catch most problems and need no extra tool: README max 100 lines, sentences max 30 words (aim for 20). The skill adds a fixed README skeleton and plain-language rules. Vale needs a style package and setup in every project; markdown linters do not check sentence length.

- `docs-check.sh` runs in the `playbook-check` workflow on every PR, and in this repo's `scripts/check.sh`.
- Adopting rewrites the README and `docs/` to the standard and lists what moved.
- Agents apply the skill on every doc change (kit `AGENTS.md` rule 2).

### Consequences

- Good: docs stay readable in every adopted project, and the check keeps them so.
- Bad: the sentence check is a heuristic; it can flag a long list item or miss a hard sentence.
