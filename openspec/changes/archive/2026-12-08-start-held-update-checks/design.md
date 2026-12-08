## Context

The update PR and the release PR are opened with the workflow's `GITHUB_TOKEN`. Since June 2026 GitHub creates their workflow runs but holds them with status `action_required` until a user with write access approves. Session start already runs `gh` with the user's own login, which has write access in their projects.

## Decisions

### Approve through the API, not by pushing

`POST /repos/{owner}/{repo}/actions/runs/{run_id}/approve` approves one held run. Session start lists runs with `status=action_required` for the head branch of each open `github-actions[bot]` PR and approves each. A push to the branch would also start the checks, but needs a real change, and an empty commit to start CI is not acceptable.

### Only bot PRs from this repository

Runs are approved only when the PR author is `github-actions[bot]` and the head branch is in the same repository. Fork PRs keep GitHub's manual approval: their code is untrusted.

### Fallback keeps today's line

GitHub documents the endpoint for fork PRs. On 2026-12-08 it also approved a held run of this repo's release PR (opened by `github-actions[bot]`): the run went from `action_required` to `in_progress`. If it answers with an error, for example without write access, session start prints the reminder with the PR link and the button name.

### Its own script

The approval lives in `.agents/scripts/approve-bot-checks.sh`, so it can be tested with a stub `gh` without running all of session start.

## Risks

- Approving runs means the workflows run with the repo's permissions. The PRs come from the project's own workflows, so this is the same trust as a push to main.
- A refused call costs one API request per held run per session; capped at the 5 PRs session start already lists.
