---
name: github-setup
description: Apply the playbook's GitHub repository standard - squash-only merges with the PR title as commit, branch ruleset with required checks, Actions allowed to open release PRs. Use when the user sets up a new repo, adopts the playbook in an existing repo, or asks about merge strategy, branch protection or release setup.
---

# GitHub setup

One standard for every repo, so Conventional Commits, releases and agents work together (ADR 0018).

## The standard

| Setting | Value | Why |
| --- | --- | --- |
| Merge methods | squash only | One commit per PR. Its message is the PR title, a Conventional Commit, so release-please reads one clean line per change. |
| Squash commit | title = PR title, body = PR body | The PR description is kept in history. |
| Branches | delete after merge, auto-merge on, update-branch button on | Less manual cleanup. |
| Default branch ruleset | PR required, no force-push, no deletion, linear history, conversations resolved | Every change is reviewed and checked. |
| Required checks | the CI checks that run on PRs | Red CI cannot merge. |
| Approvals | 0 for a solo repo, 1+ for a team | A solo developer cannot approve their own PR. |
| Bypass | repository admins, through a PR only | PRs opened by GitHub Actions (release-please) do not trigger CI, so their checks never report. An admin can still merge them. |
| Actions token | read-only by default, may create and approve PRs | Needed by release-please and the self-update. Workflows ask for write access explicitly. |

## Apply

1. Show the plan: `sh .agents/skills/github-setup/setup.sh --dry-run`
2. Ask the user to confirm. These are repository settings; they affect everyone with access.
3. Apply: `sh .agents/skills/github-setup/setup.sh` (options: `--approvals 1`, `--checks "ci,lint"`, `--repo owner/name`).
4. Run it again after you add or rename a CI job, so the required checks stay correct.

The script needs `gh` with admin rights on the repo. It runs in the sandbox (`./ap shell`) with `GH_TOKEN` set, or on the host.

## Releases

With this standard, release-please (or a similar tool) works without extra setup: every squash commit is a Conventional Commit, and the release PR merges like any other PR.
