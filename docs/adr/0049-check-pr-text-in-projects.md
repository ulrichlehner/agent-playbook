---
status: accepted
date: 2026-12-05
---

# Check the PR title and description in every project

## Context and problem

The `pr` skill and the PR template define a title and a body, but only this repo checked the title in CI (ADR 0017). In projects nothing stopped a free-form title, which becomes the squash commit and the changelog line (ADR 0018), or an empty template. Projects of the maintainer had good templates (steps to check, risk and rollback) but enforced none of them.

## Considered options

1. A kit workflow `pr-text` with a small shell check, required by `github-setup`
2. A marketplace action for Conventional PR titles, body unchecked
3. Keep the rules as text only

## Decision

Chosen option: "A kit workflow `pr-text` with a small shell check", because one script checks title and body with no third-party action, runs again when the text is edited, and an agent can run it locally before opening the PR.

- Title: Conventional Commit, at most 72 characters.
- Body: Why, What changes and Checks not empty; closing lines `Result:` and `Next:` filled. Template hints in HTML comments do not count.
- Length, like a reply (ADR 0046): Why max 3 lines and 60 words; What changes max 7 one-line bullets of max 25 words; Checks lines max 25 words; max 30 lines outside `<details>`.
- Bot PRs (Dependabot, release and update PRs) are skipped; their tools write the title.
- `github-setup` always requires `pr-text` when the workflow exists.
- The template gains an optional "How to check" section and a `Risk: ...; undo: ...` line for risky changes.

### Consequences

- Good: every squash commit is a valid Conventional Commit; an empty template cannot merge.
- Bad: one more required check; a PR opened in the GitHub UI fails until its text is filled in.

## More information

Extends ADR 0017 and ADR 0018. Migration 0012.
