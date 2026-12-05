## Why

Text that people read (docs, site copy, blog posts, release notes, PR text) often reads as if an LLM wrote it: em-dashes, filler openers, stock words, reflexive threes. Readers notice and trust it less. The playbook had plain-language rules but no rule against these tells (ADR 0054).

## What Changes

- `write-docs` skill: a "Sound human" section with the tells to avoid, for every text a person reads, not only docs.
- `docs-check.sh`: fail on an em-dash or a spaced en-dash in prose.
- `pr-text.sh`: the same dash check for PR titles and descriptions.
- `communicate` and `pr` skills point to the section.
- ADR 0054. Migration 0015: remove em-dashes from existing docs.

## Impact

- Capability: `writing-style` (new). Kit: `write-docs`, `communicate`, `pr` skills, `docs-check.sh`, `pr-text.sh`.
- Core, not a guide: every project has a README and PR text.
