## Why

An outside review of the playbook at 0.47.0 found that the core works and the rest costs more than it gives:

- **Growth without proof.** 197 PRs, 47 releases, 60 ADRs and 25 migrations in five days. Each agent slip became a rule, a script, an ADR and a migration. `evals/` has 14 tasks, and PR bodies say "Not run" (PRs 180, 185, 209). The one eval that ran (PR 175) found a bug at once (PR 178).
- **Upkeep in projects.** In Portfolio Lens, 21 of 65 PRs since adoption only update or migrate the playbook.
- **Noise at session start.** Up to five offers ask "in your first answer, every session". The `communicate` skill allows three items.
- **Rules that fight the harness.** Rule 14 says "the user asks for this every session" so a harness rule is met. Nothing measures whether it saves tokens (issue 179).
- **Setups mixed into the core.** The kit changes rulesets, requires checks and merges Dependabot PRs for every project, chosen or not. These setups are wanted: the owner uses them in every project. But they sit in the core, not in a guide, and that caused issues 144 and 167.
- **Claims ahead of facts.** "Not a new tool", three harnesses and "saves tokens" are not shown by the repo.

A study of `AGENTS.md` files supports the caution: more instructions did not raise task success and raised cost by over 20% (arXiv 2602.11988).

## What Changes

Ten action points. Each one is a workpackage in `tasks.md` and gets its own PR. Most of them remove things.

1. **Freeze.** No new kit rule, skill, check or guide until the eval baseline (point 3) is published. Bug fixes and removals go on.
2. **A bar for new rules.** A new rule or check needs the slip seen three times or in two projects, or an eval task that fails without it. A single slip stays an open issue.
3. **Evals that run.** `evals/run.sh` runs the tasks headless, with and without the kit, three runs each, and writes success, tokens and words to `evals/results/`. A PR that changes always-loaded text carries an `Eval:` line, checked in CI.
4. **Fewer PRs and releases.** One PR holds plan and build when the user agreed to the plan in chat. Releases go out once a week, or at once for a fix a project waits for.
5. **No migrations.** Remove `kit/.agents/migrations/`, the `migrate` skill, `migrate.sh`, the `migrated` lock line and the CI migration rule. An update replaces the managed files. A release that needs a step in projects says so under "After updating" in its notes, and the agent does it. **BREAKING** for the update flow.
6. **A quiet session start.** At most three items reach the user, most urgent first; the rest go to `STATUS.md`. Optional offers (guides, a new version, GitHub settings) are made once, not every session. Required actions under "Needs you" are still reminded once per session.
7. **Delegation is advice.** Rule 14 leaves `AGENTS.md` and becomes a short tip in a skill, without "the user asks for this". Rule 3 keeps the gate and drops "wins over a harness". Point 3 measures first: the tip stays only if it saves tokens.
8. **Guides are the home for opinionated setups.** The core says how the agent works. A guide is a proven, repeatable setup that a project chooses, and it may bring workflows, scripts and settings. The GitHub setup (ruleset, required checks, `github-setup`, Dependabot auto-merge, PR order, conflict and review-reply workflows) becomes the guide `github-setup`, with nothing removed from it. Adoption offers "the full set (recommended)" in one step, so a project gets every guide with one answer. A new guide needs the setup in use in two projects.
9. **README and blog post match the facts.** Each workpackage updates the README lines it changes, in the same PR. A last pass covers the rest, and the blog post on the owner's website follows in one PR there. README: say what it installs, name Claude Code as the tested harness, drop "to save tokens" until measured, and describe the project as a personal working agreement in progress. Hooks say in one line when `gh` is missing, so missing enforcement is visible. No further brand work.
10. **Decide distribution.** Compare the installer with a Claude Code plugin and a plain skills folder, with one prototype. Record the choice as an ADR. Nothing is built from it in this change.

## Impact

- **Kept as is:** the rule block, `communicate`, `spec-flow` on upstream OpenSpec, `verify`, `pr`, the Stop hook, `pr-text`, the secret scan, the footprint budget.
- **Removed:** about 25 migration files, 2 scripts, 1 skill, rule 14, four "every session" offers.
- **Projects:** one last update PR. Pending migrations disappear. Projects that already use the GitHub setup keep it as an adopted guide, with no question and no change.
- **ADRs:** one new ADR 0061 "Focus the playbook" supersedes 0030, 0042 and 0052 and amends 0022, 0025 and 0047 (0022: tooling is in scope inside a guide). Not one ADR per point.
- **Footprint:** always-loaded context shrinks by about 150 tokens (rule 14, rule 9 last sentence, shorter session-start text). The budget is lowered to match.
- **Cost:** eval runs use the Claude login the weekly self-update already uses. One full baseline is about 84 headless runs.
