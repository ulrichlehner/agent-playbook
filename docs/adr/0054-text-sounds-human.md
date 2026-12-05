---
status: accepted
date: 2026-12-05
---

# Text for people sounds human, and dashes are checked

## Context and problem

Docs, site copy, blog posts, release notes and PR text that agents write often read as if an LLM wrote them: em-dashes, filler openers, stock words such as "delve", "not just X, but Y", lists of three for rhythm, stacked hedges, scattered bold and emoji bullets. Readers spot these tells and trust the text less. The playbook had plain-language rules (ADR 0029) but nothing against these tells.

## Considered options

1. Core rules in the `write-docs` skill, with a dash check in `docs-check.sh` and `pr-text.sh`
2. An optional guide
3. Rules only, no check
4. A word-list check for stock words as well

## Decision

Chosen option: "Core rules with a dash check", because every project has a README and PR text, so the rules fit everywhere (ADR 0047), and a check holds better than a sentence.

- The list lives in `write-docs`, section "Sound human"; `communicate` and `pr` point to it.
- The check fails on an em-dash or an en-dash with spaces around it, outside code. A range such as 3–5 passes. It almost never gives a false alarm.
- Option 4 was rejected: words such as "robust" or "landscape" have real uses, so a word list would block good text.

### Consequences

- Good: the most visible tell is blocked in docs and PRs; the rest is one short list the agent reads with the doc rules.
- Bad: existing docs with em-dashes fail `docs-check.sh` until rewritten (migration 0015).

## More information

Extends ADR 0029 and ADR 0049. OpenSpec change `human-writing-style`.
