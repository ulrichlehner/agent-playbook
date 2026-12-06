---
status: accepted
date: 2026-12-06
---

# Own script for the PR dependency check

Supersedes the tool choice in [ADR 0023](0023-pr-merge-order.md). The merge-order rules of ADR 0023 stay.

## Context and problem

ADR 0023 used `gregsdennis/dependencies-action` for the `dependencies` check. A PR that depends on a private repo of another organization failed with a 404, because the workflow token cannot read that repo. The action has no option to skip such a dependency, so a valid PR stayed red (issue #140).

## Considered options

1. Wrap the action with `continue-on-error`
2. Ask projects for a token with wider access
3. A small kit script with `gh api`

## Decision

Option 3. `.agents/scripts/pr-dependencies.sh` reads the same "Depends on" forms. An open dependency fails. A number that does not exist in this repo fails. A dependency in another repo that the token cannot read is skipped with a notice that asks the reviewer to check it.

## Consequences

- Good: no third-party action in every adopted project; the check tells "cannot see" from "not found".
- Good: a stub `gh` tests the script in `scripts/check.sh`.
- Bad: a skipped dependency is checked by a person, not by CI.
- Bad: the playbook maintains the parsing that the action did.
