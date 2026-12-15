## Context

release-please keeps one open PR from `github-actions[bot]` on a `release-please--*` branch and refreshes it on every push to the default branch. Its checks start only after session start approves them (held bot runs). The ruleset lets admins merge past pending checks, so GitHub's own "checks running" hint is easy to miss.

## Decisions

- **Draft as the signal.** A draft cannot be merged by anyone, and GitHub shows it at the top of the PR and in every list. A label or a status alone can be clicked past. The `release-ready` commit status carries the reason ("Waiting: ci running", "Waiting: #281 merges itself"), since a draft says nothing about why.
- **One trigger: push to the default branch.** Every refresh of the release PR comes from such a push, and every merge that lands work is one. `pull_request` on a bot PR is held for approval, so it would not help. Session start dispatches the workflow after it approves held checks. A concurrency group cancels the older run when a new push arrives.
- **Wait inside the job.** The job polls every 20 seconds, up to 30 minutes, then leaves the PR a draft with "Waiting: …". The next push or session start picks it up. No `workflow_run` list to maintain and no events that GitHub drops for the Actions token.
- **What counts as still landing:** workflow runs on the newest default-branch commit other than this one; check runs or held runs on the release PR head; open non-draft PRs with auto-merge enabled. An open PR without auto-merge does not count: nobody knows whether it belongs in this release, and the `pr` skill already orders them.
- **Not a required check.** Normal PRs never get the status, so requiring it would block them. The draft does the blocking.

## Risks

- If the job fails between the two steps the PR stays a draft. The user can still click "Ready for review"; the next push fixes it.
- release-please updates a draft PR like any other (it finds its PR by label and branch).
