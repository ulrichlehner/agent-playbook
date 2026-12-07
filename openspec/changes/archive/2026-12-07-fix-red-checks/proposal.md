## Why

Agents leave red checks behind. In an adopting project an agent opened a PR, ran its local checks, reported "Next: nothing" and stopped while `playbook-files` was red. The cause was its own edit (a reworded `Spec:` line in the PR template broke the check of migration 0013), and its Checks section claimed a pass for a command whose path does not exist. The `pr` skill already says "Ready means green: wait for the checks, fix what fails" (PR 163), but that is a sentence, and a sentence loses to a harness that ends the turn once the work looks done (the same lesson as ADR 0051 and the after-push hook). A PR left red is also not picked up by the next session: session start reports red main and Dependabot PRs, but not other open PRs with failed checks.

## What Changes

- **New stop hook `.agents/scripts/before-stop.sh`** (Claude Code and Codex `Stop` event): when the current branch has an open PR with a failed or pending check, it keeps the agent working once per state with "wait for the checks, then fix what fails, or say why you cannot". Silent when green, with no PR, or without `gh`.
- **Session start:** lists every open PR with a failed check (agent, user, Dependabot, update and release PRs) and says to fix them before other work. The latest run per check counts, so a cancelled older run does not show.
- **Clear failure in `migrate.sh --check`:** prints `FAIL <migration>` for the check that failed. Today the log lists every check and ends with exit 1, so neither agent nor user can see which one broke.
- **Installer:** merges the stop hook into existing `.claude/settings.json` and `.codex/hooks.json`, like the after-push hook.

## Impact

- Capability `pull-requests` (two added requirements). Kit: new `before-stop.sh`, `session-start.sh`, `migrate.sh`, `.claude/settings.json`, `.codex/hooks.json`, `install.sh`.
- Migration 0019 (notice only; the installer adds the hook).
- Footprint: about +40 tokens in session-start output, only when a PR is red. The hook adds nothing to context while checks are green. No skill text grows.
- Proof: tests in `scripts/check.sh` with a stub `gh` (red, pending, green, no PR, same state twice); a new eval task where a PR check fails after the agent's push.
