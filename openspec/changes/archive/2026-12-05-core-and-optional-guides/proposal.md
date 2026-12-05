## Why

Every standard was mandatory, so a project had to apply UI design, testing and others before an update could finish. One project was blocked by the UI migration. Offers and new versions were easy to miss (ADR 0047).

## What Changes

- Core rules stay in `AGENTS.md`. Testing, UI design, maintenance, CI speed and dev tooling become optional guides (`.agents/guides.md`), each a skill with an "Adopt" section and a check.
- `guides.sh` lists, records and checks guides; `./agent guides` picks them in a terminal; the `guides` skill offers them in chat as one multi-select question.
- Session start offers open guides every session until decided, and shows a newer playbook version with what it brings every session until updated.
- Guide migrations 0004 and 0008 to 0011 are removed (0.x, no outside users); their numbers stay retired.

## Impact

- Capabilities: new `guides`. Kit: `AGENTS.md` rules 5, 9, 12, 14 to 16; five skills; installer, migrate.sh, due.sh, session start, `./agent`.
- Migration: none - 0.x ground truth rebased; open guides are offered at the next session start.
