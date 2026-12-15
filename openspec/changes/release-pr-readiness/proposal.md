## Why

The release PR looked mergeable while it was not. Right after a feature PR merged, release-please was still refreshing the release PR and its checks were starting again. Nothing on the release PR said so: it is a bot PR, admins may merge it past the ruleset, and the `pr` skill only says "merge it last". A user who merges in that window ships a release without the change that just landed, or with checks that never finished.

## What Changes

- **Release PR shows its state:** a new kit workflow `release-ready` (guide `github-setup`) runs after every push to the default branch. It keeps the release PR a **draft** while anything is still landing and adds a `release-ready` status that names what it waits for: a workflow still running on the default branch (release-please refreshing), checks still running or held on the release PR, or open PRs with auto-merge on. When all of that is done and green it marks the PR ready for review with the status "Safe to merge". A failed check keeps it a draft and names the check.
- **Draft, not only a status:** GitHub cannot merge a draft, even with the admin bypass. That makes "not ready" impossible to miss and impossible to click through.
- **Session start:** names a draft release PR as "not ready yet" instead of asking the user to merge it. After it approves held checks it starts `release-ready` again, so the status catches up without a new push.
- **`pr` skill:** the "merge the release PR last" line points to the draft and the status instead of asking the agent to judge.

## Impact

- Kit: `.github/workflows/release-ready.yml` and `.agents/scripts/release-ready.sh` (new, guide `github-setup`), `session-start.sh`, `approve-bot-checks.sh`, `pr` skill, `guides.md`, `UPDATING.md` (Dependabot `exclude-paths`).
- Projects with the `github-setup` guide get it with the next update. Projects without a release PR are unaffected: the workflow exits when there is none.
- Footprint: one line in the `pr` skill changes; the workflow and script are not loaded into context.
- CI minutes: one short job per push to the default branch that waits for the release PR's checks (capped at 30 minutes).
