## Why

A review on 2026-12-11 found that all nine workflow files differed between two releases, so every project's update PR waited for an agent session before it could merge. A PR merged earlier left the old workflow files in place and nothing caught up. The kit's Dependabot file excluded three of the nine managed workflows, so Dependabot in a project could open PRs against files it must not edit. The user agreed to the fixes in chat on the same day.

## What Changes

- **Rare workflow changes:** a PR in this repo that changes a kit workflow file needs a `Workflows:` line with the reason. Action pins move at most once a month, in one PR.
- **Old workflows keep working:** a check fails when the kit drops a script that the workflows of the last release call.
- **Catch-up after an early merge:** a bot update that could not write workflow files records `workflows behind` in the lock. Session start has the agent finish it; a normal install drops the line.
- **Dependabot list:** the kit's `dependabot.yml` excludes all nine managed workflows, and a check keeps the list complete.

## Impact

- Specs: `playbook-updates`.
- Kit: `install.sh`, `session-start.sh`, `playbook-update.sh` (PR text), `dependabot.yml`, `UPDATING.md`.
- This repo: `scripts/check-workflows.sh`, the `repo-text` workflow, `docs/maintenance.md`, tests in `scripts/check.sh`.
- Projects: one step in `UPDATING.md` (complete the exclude list).
