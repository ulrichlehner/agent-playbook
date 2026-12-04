## Why

Agents set up user interfaces again and again and repeat the same defects: partial token sets, contrast judged by eye, sideways scroll on phones, no feedback on clicks. Users also need to trust that an update never changes their UI without their OK (ADR 0043).

## What Changes

- New kit skill `ui-design` with `checklist.md` and `literals.sh` (raw colours outside the token source).
- Kit rule 14 and a glossary term. Migration 0009 writes a design brief and a read-only audit; it changes no visible UI.
- Eval task 04.

## Impact

- New capability: `ui-design`. Kit: `AGENTS.md`, `.agents/skills/ui-design/`, glossary, migration 0009. README, ADR 0043.
