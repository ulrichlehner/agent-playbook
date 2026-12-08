One PR per numbered group. Order: 1, then 2, then the rest; 5 waits for the baseline of 2.

## 1. Process: freeze, bar for rules, fewer PRs and releases

- [x] 1.1 `CONTRIBUTING.md` and the repo's own rules in `AGENTS.md` (above the block): the freeze until the baseline, the bar for a new rule, one PR for plan and build after a go in chat
- [x] 1.2 `retro` skill and session start in this repo: a report from a project stays an open issue until the bar is met; no fix is planned for a single slip
- [x] 1.3 Release: merge the release PR once a week; `docs/maintenance.md` says when a fix release goes out at once
- [x] 1.4 Refresh this repo's stale `.agents/STATUS.md`
- [x] 1.5 ADR 0061 "Focus the playbook" (supersedes 0030, 0042, 0052; amends 0025, 0047)

## 2. Evals that run

- [x] 2.1 `evals/run.sh <task>... [--no-kit] [--runs N]`: sample repo, headless run, tokens and words from the JSON output, rubric checks; shellcheck clean
- [x] 2.2 Rubric lines of the 14 tasks as script checks where possible; the rest scored by a judge call
- [x] 2.3 Workflow `evals.yml` (manual start); results committed to `evals/results/<version>.md`
- [x] 2.4 Baseline: all tasks, with and without the kit, 3 runs; add the cost of one whole small feature to `docs/footprint.md`
- [x] 2.5 CI: a PR that changes `kit/AGENTS.md`, `communicate`, a skill description or session-start text needs `Eval: <result>` or `Eval: none - <reason>`
- [x] 2.6 Report the baseline to the user: which rules show a gain, which do not

## 3. No migrations

- [x] 3.1 Remove `kit/.agents/migrations/`, the `migrate` skill, `migrate.sh`, the session-start migration block, `./agent version` migration output
- [x] 3.2 Installer: drop the `migrated` lock line; update removes the old files in projects
- [x] 3.3 Remove `scripts/check-migration.sh`, repo rule 4 and the `Migration:` line from the PR template and `pr` skill
- [x] 3.4 Release notes: an "After updating" section for steps in projects; session start points the agent at it; breaking steps ask first
- [x] 3.5 Reword spec scenarios that name a migration (`ui-design`, `maintenance`, `testing`, `guides`)

## 4. Quiet session start

- [x] 4.1 `session-start.sh`: at most 3 items for the user, in a fixed order of urgency; the rest go to `STATUS.md`
- [x] 4.2 Guides, a new version and GitHub settings drift: offered once, recorded in the lock; remove "every session" and "never skip it"
- [x] 4.3 `AGENTS.md` rule 9: drop "Offer open guides every session until the user decides"
- [x] 4.4 One line when `gh` is missing or hooks cannot run: "PR checks are not watched here"
- [x] 4.5 Stub tests in `scripts/check.sh` for the cap and for offered-once

## 5. Delegation is advice (after the baseline)

- [x] 5.1 Eval: one search-heavy task with and without rule 14; compare tokens and success
- [x] 5.2 Remove rule 14 and the opening line's "(rule 14)" from `kit/AGENTS.md`; a tip in the `spec-flow` skill only if 5.1 shows a gain (no tip: 5.1 shows no clear gain, see `evals/README.md`)
- [x] 5.3 Rule 3: replace "wins over a harness" with "the proposal is a step you can undo, so take it at once"
- [x] 5.4 Lower the always-loaded budgets in `scripts/footprint.sh` to the new numbers

## 6. Guides as the home for opinionated setups

- [x] 6.1 New guide `github-setup` in `kit/.agents/guides.md`: `github-setup`, ruleset, required checks, `dependabot-automerge`, `pr-dependencies`, `pr-conflicts`, `review-replies`
- [x] 6.2 Core install keeps `pr-text`, `secret-scan`, `playbook-check`, `playbook-update`; the installer adds the other workflows only when the guide is adopted
- [x] 6.3 `guides.sh --keep-met`: a project that has the ruleset keeps the guide without a question
- [x] 6.4 Rule 11 and the skill list: `github-setup` listed only when adopted
- [x] 6.5 Adoption (`ADOPT.md`, `guides` skill, `./agent guides`): one question with "The full set (recommended)", "Let me pick", "Core only"
- [x] 6.6 `docs/guides.md` and README: what the core is, what a guide is, and that guides are the author's opinionated setups
- [x] 6.7 `CONTRIBUTING.md`: a new guide needs the setup in use in two projects

## 7. README and blog post match the facts

- [x] 7.1 README: what it installs in plain words; "tested with Claude Code; Codex and opencode get the same rules, not yet tested"; no "to save tokens" until 2.4 shows it; "a personal working agreement, in progress"
- [x] 7.2 README and `docs/helpers.md`: the steps only the user can do, listed once
- [x] 7.3 Workpackages 3, 4, 5 and 6 each update their README lines in their own PR: updates without migrations, the quiet session start, no "cheaper sub-agents" principle, core and guides with the `github-setup` guide and the full set
- [x] 7.4 README pictures (`journey`, `before-after`, `chat`) where their text names a removed part; the user reviews visuals in chat before merge (checked: none names a removed part, no change)
- [x] 7.5 Blog post in the owner's website repo: one PR after workpackages 3 to 6 are released, with the same wording as the README, the work-in-progress notice, and no ADR names
- [x] 7.6 Repo description on GitHub to match (the user applies it)

## 8. Decide distribution

- [x] 8.1 Prototype: the core skills and hooks as a Claude Code plugin in a scratch branch
- [x] 8.2 Compare installer, plugin and plain skills folder: update path, harness reach, files in the project (see `distribution.md`)
- [x] 8.3 The user decides; record it as an ADR; a build is its own change (decided 2026-12-08: keep the installer, ADR 0062)
