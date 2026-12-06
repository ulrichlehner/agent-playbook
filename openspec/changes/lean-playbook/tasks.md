One commit per workpackage, in one PR.

## 1. Measure and budget

- [x] 1.1 `scripts/footprint.sh` (bytes / 4) and `docs/footprint.md` with today's numbers
- [x] 1.2 `scripts/check.sh`: budgets and stale `docs/footprint.md`; CI: `Footprint:` line when the total grows
- [x] 1.3 ADR 0057 (extends ADR 0003); `AGENTS.md` repo rule 5 names the token budgets

## 2. Consistency checks

- [x] 2.1 `scripts/check.sh`: dead references, orphan skills, unarchived finished changes, repeated sentences
- [x] 2.2 Archive the 11 finished OpenSpec changes and sync their specs

## 3. Trims

- [ ] 3.1 Guide skills install to `.agents/guides/`; `guides.sh` links adopted ones; installer smoke test covers it
- [ ] 3.2 Skill descriptions max 200 characters, use case first
- [ ] 3.3 Playbook block: move details of rules 2, 12 and 14 into their skills
- [ ] 3.4 `communicate`: key rules first, shorter; run the reply evals

## 4. Review

- [ ] 4.1 "Lean review" step in `docs/maintenance.md`; eval for a planted contradiction
