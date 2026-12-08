## Why

On 2026-12-08 the user asked whether their agent runs `./agent update` after each playbook release. It does not need to: the `playbook-update` workflow in the project updates the files and opens the update PR. One step still falls to the user. GitHub holds the checks of a PR that `github-actions[bot]` opened until someone with write access approves them ([GitHub changelog, 2026-06-11](https://github.blog/changelog/2026-06-11-bot-created-pull-requests-can-run-workflows-if-approved/)). Session start then tells the user to open the PR and click "Approve workflows to run". That is a GitHub mechanic the user has to learn, against ADR 0059 (the user never needs the docs). This repo's own release PR has the same held checks.

## What Changes

- **Session start approves held checks of bot PRs itself:** for each open PR by `github-actions[bot]` whose workflow runs wait for approval (`action_required`), the agent's own GitHub login approves them through the REST API. The user is told nothing unless a check then fails.
- **Fallback:** when the approval is refused (no write access, or the API does not accept bot PRs), session start keeps today's line, with the PR link and the one button to click.
- **Update PR text:** the "Checks" line in the update PR body says the agent starts the checks at the next session start, instead of asking the reader to approve them.

## Impact

- New capability `playbook-updates`: how an update reaches a project and what the user does.
- Kit: new `approve-bot-checks.sh`, `session-start.sh`, `playbook-update.sh` (PR body text). No skill or `AGENTS.md` text, so the context footprint does not change.
- Migration: none needed; the next playbook update brings the scripts.
- Proof: first task proves the approval call on a real held bot PR (this repo's next release PR). If GitHub refuses it, the plan stops at the fallback and the docs say so.
