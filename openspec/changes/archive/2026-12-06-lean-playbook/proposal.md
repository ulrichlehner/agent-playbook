## Why

Every adopting project pays for the playbook in every session, before the agent does any work. Today that cost is unmeasured and only one part of it has a limit (60 lines of `AGENTS.md`). Measured on v0.38.0, with about 4 characters per token:

| Loaded | When | Size |
| --- | --- | --- |
| Playbook block in `AGENTS.md` | every session | ~1,100 tokens |
| Skill list (25 names and descriptions) | every session | ~1,900 tokens |
| Session-start output | every session | 0 to ~250 tokens |
| `communicate` skill | nearly every reply | ~1,500 tokens |

The skill list is the urgent part. Claude Code gives the whole list about 1 % of the context window (~2,000 tokens at 200k) and drops descriptions when it overflows. The playbook alone fills ~95 % of it, so a project with a few skills of its own loses descriptions, and agents stop finding skills. Five of the listed skills are optional guides the project may never adopt (~450 tokens).

Quality also drifts with no check. 11 finished OpenSpec changes were never archived, so `openspec/specs/` lags the kit. Some rules are stated twice: the session-start offers are in rule 12 and again in the script output.

## What Changes

- **Measure:** `scripts/footprint.sh` reports the tokens of each loaded part: playbook block, skill list, worst-case session-start output and skill bodies. The numbers live in `docs/footprint.md`, so its git history is the trend over time.
- **Budgets in CI:** the check fails when a part is over its budget, or when `docs/footprint.md` does not match the kit. A PR that grows the footprint states `Footprint: +N - <reason>` in its body, like the `Migration:` line. Shrinking needs no reason.
- **Consistency checks in CI:** dead references in the kit (paths, skills, scripts, ADRs) and skills that no rule or guide names. Also finished OpenSpec changes that are not archived, and the same sentence in two kit files.
- **Logic and practicability review:** a new step in the weekly self-update procedure (`docs/maintenance.md`) reads the loaded set as a new agent would. It opens one PR for contradictions, stale advice, rules that a check could replace, and trims, with the footprint trend.
- **First trims, no loss of essentials:** list only adopted guide skills, and keep descriptions to 200 characters with the use case first. Move details of the long rules 2, 12 and 14 into the skills they name, and put the key rules of `communicate` first. Archive the 11 finished changes. Every core rule, ADR and check stays.
- **Budgets after the trims:** playbook block 900, skill list 1,200, session-start text (all branches) 700, `communicate` 1,100, total 3,700 tokens; each `SKILL.md` 1,500 and each description 200 characters. Measured that way, the total drops from ~5,300 to ~3,600 tokens.

## Impact

- Capability: `context-budget` (new). Kit: `AGENTS.md`, skill descriptions, `communicate`, `guides.sh`, installer. Repo: `scripts/check.sh`, `scripts/footprint.sh`, `docs/footprint.md`, `docs/maintenance.md`, CI.
- ADR 0057 extends ADR 0003 (minimal always-loaded context) from a line limit to measured token budgets.
- Migration: none. Playbook files are managed and replaced by the update; while 0.x no migration paths are needed. Hiding unadopted guides changes nothing in a project's own files.
