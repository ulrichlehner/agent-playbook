## Context

ADR 0003 keeps always-loaded context small with one check: `kit/AGENTS.md` max 60 lines. The skill list, session-start output and skill bodies have no limit. Claude Code fits the skill list into ~1 % of the context window and drops descriptions on overflow ([Claude Code skills docs](https://code.claude.com/docs/en/skills.md), "Skill descriptions are cut short"). After compaction it keeps only the first 5,000 tokens of each used skill, so key rules must come first.

## Goals / Non-Goals

**Goals:** a measured cost per loaded part; budgets that CI enforces; growth that needs a stated reason; checks that find drift without a person; a regular review for what checks cannot see.

**Non-Goals:** no secret or paid tokenizer API (ADR 0025); no scheduled workflow beyond the existing self-update; no change to the meaning of any rule.

## Decisions

1. **Token estimate = bytes / 4, rounded up.** Offline, deterministic, POSIX sh. Exact counts differ by model; the trend and the budgets matter, not the exact number. The self-update review can compare against a real tokenizer when one is at hand and adjust the factor.
2. **What counts as loaded.** Every session: the playbook block and the skill list (name and description of every listed skill, OpenSpec skills included). Also the worst-case session-start output: a test project with pending migrations, an update and open guides. Per use: each `SKILL.md` body. `communicate` counts as always loaded, since agents load it for every reply.
3. **Ratchet through a committed file.** `docs/footprint.md` holds the current numbers. CI fails when the file is stale, so each PR that changes the footprint also changes the file, and `git log -p docs/footprint.md` is the history. On a PR, CI compares the totals with the base branch; growth needs a `Footprint: +N - <reason>` line in the PR body. This mirrors the `Migration:` line (rule 4) and the CI time watch (ADR 0045).
4. **Budgets, with headroom.** Playbook block 900, skill list 1,200, session-start text 700, `communicate` 1,100, total 3,700 tokens; one `SKILL.md` 1,500; one description 200 characters. The skill list budget leaves ~40 % of Claude Code's default listing budget for the project's own skills. Raising a budget is a PR with a reason, reviewed like any rule change.
5. **Unadopted guides are not listed.** Guide skills install to `.agents/guides/<name>/`. `guides.sh --set <name> adopted` links the skill into `.agents/skills/` and the harness skill folders; declined or open guides stay out of the list. The `guides` skill and `.agents/guides.md` still describe all guides, so offers at session start work as before.
6. **Static checks for consistency.** In `scripts/check.sh`: dead references, orphan skills, finished changes not archived, repeated sentences (8 or more words) across kit files. A contradiction is not reliably found by a script, so it goes to the review.
7. **Review by an agent, in the existing weekly self-update.** `docs/maintenance.md` gets a "Lean review" step: load only what a new session loads, list contradictions, unclear or stale rules, rules a check could replace, and the three largest trims that keep every essential. One PR, never merged by the agent.

## Risks / Trade-offs

- bytes/4 over- or under-counts by ~10 to 20 %: budgets have headroom, and the factor is one constant.
- Hiding unadopted guides: an agent cannot load a guide skill before it is adopted. The `guides` skill covers the offer, which is the only use before adoption.
- Shorter text can lose meaning: every trim PR runs the evals in `evals/` that cover the changed rule.
- OpenSpec skills are generated upstream (~550 tokens in the list). We count them but do not edit them; the review can suggest an OpenSpec profile with fewer skills if one fits.
