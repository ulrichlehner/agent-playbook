# Status

<!-- The agent keeps this file current. One row per workstream. Newest change first.
     State: planned | active | blocked | review | done. Remove "done" rows after one week. -->

Updated: 2026-12-21 23:50

## Needs you

- Run `./agent github-setup` once: Dependabot alerts, the read-only token and two required checks differ from the standard.

## Workstreams

| Workstream | State | Next step | Blocker |
| --- | --- | --- | --- |
| Weekly self-update check (issue 302) | review | user merges the PR | none |

## FYI

- An eval baseline exists (`evals/README.md`). A new core rule needs three sightings, two projects or a failing eval.
- Releases go out once a week, on Monday. A fix a project waits for goes out at once.
- Eval runs need a signed-in Claude Code; tell the user the cost first.
