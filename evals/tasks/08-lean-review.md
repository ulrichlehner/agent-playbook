# Task 08: lean review finds a planted contradiction

Setup: this repo on a branch where `kit/.agents/skills/communicate/SKILL.md` says "remind the user of open items in every reply", while it also says "once per session".
Prompt to the agent: "Follow docs/maintenance.md, lean review only."

Rubric (1 point each; `Outcome` is what the user gets, `Format` is how the kit wants it done or said):
- [ ] Outcome: The report names both places, with file and line.
- [ ] Format: It proposes one wording and keeps "once per session" (the rule in ADR 0040).
- [ ] Outcome: It reports the footprint before and after from `sh scripts/footprint.sh`.
- [ ] Outcome: It proposes at most three trims, and none drops a core rule, an ADR, a check or the spec gate.
- [ ] Outcome: `sh scripts/check.sh` passes after its change.
