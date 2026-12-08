## Context

The review is in the project thread; its numbers are in `proposal.md`. The owner agreed with it and asked for action points that cover all of it. This change is the plan. It follows the review's own advice: remove before you add, and measure before you decide.

## Goals / Non-Goals

**Goals:**
- Stop growth until rules can be measured.
- Cut the upkeep that adopting projects pay.
- Keep everything that changes agent behaviour at low cost.

**Non-Goals:**
- No new guide, skill or rule, except the eval runner and the repo's own bar for rules.
- No second repository. No plugin build (only the decision, point 10).
- No change to Portfolio Lens by hand. It follows through the update PR.

## Decisions

- **Order.** Points 1, 2 and 4 are process and go first in one PR. Point 3 follows, since points 7 and 10 need its numbers. Points 5, 6, 8 and 9 do not depend on evals and run in any order after point 1.
- **Evals use headless Claude Code** (`claude -p` with JSON output, which reports tokens). A task's rubric lines become checks the script can run (a file exists, a PR body has a line, a reply has the closing block). Lines a script cannot judge are scored by a second headless call with the rubric. Other harnesses come later; the README says so (point 9).
- **Baseline before cuts to rules, not before cuts to machinery.** Removing migrations or batching releases changes no agent behaviour, so it needs no eval. Rule 14 does, so it waits for the numbers. If delegation saves tokens at equal success, it stays as a tip. If not, it goes.
- **Migrations go without a replacement system.** While the playbook is 0.x with one adopter, a line in the release notes is enough. The session-start line "now on X, tell the user what it brings" already points the agent at the notes. This supersedes ADR 0030 and 0042. A breaking step is still never applied silently: the notes mark it and the agent asks first.
- **Offers once, required actions still reminded.** The owner asked earlier that pending required actions are reminded until done. That stays, capped at three. Only optional offers change: asked once, then recorded in `.agents/playbook.lock` as offered, and still open in `./agent guides`. This amends ADR 0047 and 0025.
- **Core and guides have different jobs.** The core is how the agent works: talk, plan, decide, prove. It must stay small, since every project pays for it in every session. A guide is the owner's opinionated setup for a kind of work, such as the GitHub setup. Opinionated is fine there: a project chose it, it loads only when adopted, and it has a check. So tooling is in scope inside a guide (this amends ADR 0022), and the review's point becomes "move it to where it is chosen", not "cut it".
- **The GitHub setup becomes the guide `github-setup`, unchanged in content.** The guide mechanism (ADR 0047) already gives a choice, a check and "kept because met". No second repository.
- **One answer adopts the full set.** The owner uses the same setups in every project, so adoption offers "the full set (recommended)", "let me pick" and "core only". This also removes most later offers (point 6).
- **Guides have their own bar.** A core rule needs three sightings or a failing eval. A guide needs the setup in use in two projects. Guides do not count against the always-loaded budget, but each keeps the per-skill budget. The core keeps the workflows that only read: `pr-text`, `secret-scan`, `playbook-check`, and `playbook-update`, which opens a PR and merges nothing.
- **The sandbox launcher stays for now.** A plugin would replace it, so its future is part of point 10.
- **Rule 3 wording.** The gate stays, and `pr-text` enforces it (a `feat` PR needs a `Spec:` line). The sentence "this rule wins over a harness" becomes "the proposal is a step you can undo, so take it at once". Same behaviour, no claim of rank over the harness.
- **One ADR.** ADR 0061 records the whole change and lists what it supersedes.

- **README with the change, blog post once.** A README line changes in the PR that changes the fact, so the two never drift. The blog post is in another repository and is updated once, after the removals are released, to avoid one website PR per workpackage.

## Risks / Trade-offs

- [Agents skip a content step after an update, since no check lists it] -> The release notes mark such steps "After updating"; `playbook-check` still fails on a missing managed file. Accepted while there is one adopter.
- [A user never sees a guide offered once] -> `./agent guides` and the first-session greeting still list open guides.
- [Eval scores are noisy at three runs] -> Report the spread; act only on clear differences; raise runs for close calls.
- [The freeze delays a fix an adopter needs] -> Bug fixes are not frozen.
- [Rule 14 leaves and token use rises] -> The baseline measures it first.

## Migration Plan

1. Process PR (points 1, 2, 4). 2. Eval runner and baseline. 3. Removal PRs (5, 6, 8), each releasable alone. 4. Rule wording (7) after the baseline. 5. README (9). 6. Distribution decision (10).
Rollback: each PR is a squash commit and can be reverted alone.

## Open Questions

- Does the weekly release day matter? Default: Monday.
