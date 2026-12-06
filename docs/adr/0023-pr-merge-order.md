---
status: accepted
date: 2026-12-04
---

# Enforce PR merge order with stacks and a dependency check

## Context and problem

Agents open many PRs in parallel. Some need another PR first. Merged in the wrong order, main breaks or a release misses a change. The order must be enforced, not only described.

## Considered options

1. GitHub stacked PRs for chains, plus an existing dependency check action for independent PRs
2. Merge queue
3. Our own ordering script

## Decision

Chosen option: "Stacked PRs plus a dependency check", because both are existing tools (ADR 0022) and together cover both cases.

- A chain of PRs that build on each other is a [stacked PR](https://docs.github.com/en/pull-requests/reference/stacked-pull-requests) (generally available on all github.com plans since 2026-10). GitHub merges a stack bottom-up and checks every PR below.
- An independent PR that needs another one says `Depends on #N` in its description. [gregsdennis/dependencies-action](https://github.com/gregsdennis/dependencies-action), pinned by commit (replaced by a kit script, [ADR 0056](0056-own-pr-dependency-check.md)), fails the `dependencies` check while #N is open. `github-setup` makes that check required.
- The release PR is merged last. Its checks do not run (ADR 0018), so this is an instruction in the `pr` skill.

A merge queue orders merges but does not know about dependencies between PRs.

### Consequences

- Good: a PR cannot merge before what it needs; no new tool to maintain.
- Bad: the check does not re-run by itself when the dependency merges. Update the branch to re-run it.
- Bad: it depends on a third-party action. It runs with read-only permissions and is pinned by commit.

## More information

- [Stacked pull requests are generally available](https://github.blog/changelog/2026-10-06-stacked-pull-requests-generally-available)
