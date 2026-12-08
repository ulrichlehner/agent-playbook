---
status: accepted
date: 2026-12-08
---

# Focus the playbook: prove rules, cut upkeep, guides for setups

Supersedes [ADR 0030](0030-migrations-for-changed-standards.md), [ADR 0042](0042-breaking-migrations.md) and [ADR 0052](0052-right-size-models.md). Amends [ADR 0022](0022-scope-instructions-not-tooling.md), [ADR 0025](0025-automatic-updates-in-projects.md) and [ADR 0047](0047-core-and-optional-guides.md).

## Context and problem

An outside review at 0.47.0 found a sound core and too much around it. In five days the repo had 197 PRs, 47 releases, 60 ADRs and 25 migrations. Each agent slip became a rule, a script, an ADR and a migration. The evals that should prove a rule were written and not run. In the first adopting project, a third of the PRs since adoption only updated or migrated the playbook. Session start could ask five things "every session". Rule 14 was worded as a request of the user to get past a harness rule, and nothing measured it. The GitHub setup was installed in every project, chosen or not.

## Considered options

1. Freeze growth, measure, remove upkeep, and give opinionated setups a home in guides
2. Go on as before and trim text only
3. Reduce the playbook to the rule block and drop guides and tooling

## Decision

Chosen option: "Freeze, measure, remove, and guides for setups", because it keeps what changes agent behaviour, keeps the setups the owner uses in every project, and stops growth that nothing proves. The plan is `openspec/changes/focus-the-playbook`.

- **Proof before growth.** No new core rule, skill, check or guide until an eval baseline exists. After it, a core rule needs three sightings, two projects or a failing eval. A single slip stays an open issue.
- **Evals run.** One command runs the tasks with and without the kit and records success, tokens and words. A change to always-loaded text shows its eval.
- **Less volume.** One PR for plan and build after a go in chat. One release per week.
- **No migrations.** An update replaces the managed files. Release notes name a step for projects under "After updating". A breaking step is still never applied without the user's go. This replaces ADR 0030 and ADR 0042.
- **A quiet session start.** At most three items for the user. Optional offers are made once; required actions are still reminded. This changes the "never missed" offers of ADR 0047 and the version news of ADR 0025.
- **Delegation is advice.** It leaves the rule block and stays as a tip only if the evals show a saving. The playbook does not claim rank over a harness or speak for the user. This replaces ADR 0052.
- **Core and guides.** The core is how the agent works and stays small. A guide is an opinionated setup that a project chooses; it may bring workflows, scripts and settings, and needs the setup in use in two projects. The GitHub setup becomes a guide with its content unchanged, and one answer adopts the full set. So tooling is in scope inside a guide, which changes ADR 0022.
- **Claims follow facts.** The README changes with each change. The distribution form (installer, plugin or skills folder) gets its own decision.

### Consequences

- Good: fewer PRs in adopting projects, fewer interruptions, and numbers to decide on.
- Good: one record for the whole change, not one per point.
- Bad: no script counts the content steps after an update, so one can be missed. Accepted while there is one adopter.
- Bad: a new rule takes longer to arrive. That is the intent.
- Until each workpackage is built, the kit still holds the parts this record removes: migrations, rule 14 and the repeated offers.

## More information

- [Evaluating AGENTS.md: are repository-level context files helpful for coding agents?](https://arxiv.org/abs/2602.11988)
