# Status

<!-- The agent keeps this file current. One row per workstream. Newest change first.
     State: planned | active | blocked | review | done. Remove "done" rows after one week. -->

Updated: 2026-12-08 17:10

## Needs you

- (nothing)

## Workstreams

| Workstream | State | Next step | Blocker |
| --- | --- | --- | --- |
| focus-the-playbook 1: process (freeze, bar for rules, weekly release) | review | user merges the PR | none |
| focus-the-playbook 2: evals that run, baseline | planned | agent builds `evals/run.sh`, then reports the cost of two tasks before the full run | workpackage 1 |
| focus-the-playbook 3, 4, 6, 7: no migrations, quiet session start, guides for setups, README and blog | planned | one PR each | workpackage 1 |
| focus-the-playbook 5, 8: delegation as advice, distribution decision | planned | after the baseline | workpackage 2 |

## FYI

- Growth is frozen until the eval baseline exists: bug fixes and removals only (`CONTRIBUTING.md`, ADR 0061).
- Releases go out once a week, on Monday. A fix a project waits for goes out at once.
- Plan and review numbers: `openspec/changes/focus-the-playbook/proposal.md`.
