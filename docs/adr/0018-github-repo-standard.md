---
status: accepted
date: 2026-12-04
---

# One GitHub repository standard: squash merge, rulesets, short PRs

## Context and problem

Conventional Commits and automated releases (ADR 0017) only work if every commit on the default branch is a clean Conventional Commit. Merge commits and free-form PR descriptions break that, and long PR descriptions overload reviewers (ADR 0014).

## Considered options

1. Squash-only merge with the PR title as commit, a default-branch ruleset with required checks, a short PR template, applied by one script
2. Merge commits, and check every commit inside the PR
3. Rebase merge
4. Document the settings and let each user click them

## Decision

Chosen option: "Squash-only merge with the PR title as commit, a ruleset, a short PR template, applied by one script", because one PR becomes one Conventional Commit, release-please reads it directly, and the script makes the setup a one-minute task.

- `pr` skill and `.github/pull_request_template.md`: Conventional Commit title, why first, 3-7 bullets, checks with results, closing block, max 30 lines.
- `github-setup` skill, run as `./agent github-setup` from one terminal (gh and the GitHub login live in the sandbox; device-code login; one confirmation; idempotent; `--dry-run`): squash only (title = PR title, body = PR body), delete branch on merge, auto-merge; Actions token read-only by default but allowed to create PRs; ruleset on the default branch: PR required, approvals 0 (solo) or more, conversations resolved, required checks from the last PR, no force-push, no deletion, linear history.
- Repository admins can bypass the ruleset through a PR. Reason: PRs opened with the Actions token (release-please, self-update) do not trigger CI, so their required checks never report.

### Consequences

- Good: clean history, correct changelogs, same setup in every repo, short PRs.
- Bad: repository settings change for everyone; the skill asks the user before it applies them.
- Bad: bot PRs skip CI unless a GitHub App token or PAT is used; admins merge them through the bypass.

## More information

- [GitHub rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets)
- Related: ADR 0014, ADR 0017.
