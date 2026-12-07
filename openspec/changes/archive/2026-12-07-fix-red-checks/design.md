## Context

PR 163 added "Ready means green" to the `pr` skill. The first adopting project showed it is not enough: the agent opened a PR, its own edit failed a CI check, and it ended its turn with "Next: nothing". Nobody looks at the PR until the user does. Rules that compete with a harness's "you are done" default need a trigger at the moment they apply (ADR 0051, after-push hook).

## Decisions

### A stop hook, not more text

Claude Code and Codex both run a `Stop` hook when the agent is about to end its turn, and both accept `{"decision":"block","reason":"..."}` to continue with `reason` as the next instruction. `before-stop.sh`:

1. Exits silently unless `gh` works and the current branch is not the default branch.
2. Reads the open PR for the branch and its check rollup (one `gh pr view` call). Per check name only the newest run counts.
3. A check that failed: block with the PR, the failed names and "find the cause (`gh run view <id> --log-failed`), fix it and push; if it is not caused by your change or needs the user, say so in your reply".
4. A check still running: block with "wait (`gh pr checks <n> --watch`), then fix what fails".
5. Green, no PR, or checks held for approval (`action_required`): silent.

### No loops

The hook blocks at most once per state. It stores `<head sha> <state>` in the git dir and stays silent when the state did not change since its last block. A new push or a pending check that turns red is a new state, so it blocks again; an agent that cannot fix a check is not held forever. It does not rely on `stop_hook_active`, which stays set for the whole continued turn and would miss the pending-to-red step.

### Session start covers what the hook cannot

A session can end red anyway (user stopped it, harness without hooks, CI turned red later). Session start lists open PRs with a failed check, any author, up to 5, and says to fix them first (`verify` skill) and tell the user in one line. This replaces nothing: the Dependabot line still asks for upgrade work, red main still comes first.

### Name the failing migration

`migrate.sh --check` prints `FAIL <id>` for each failing check, so the CI log and the agent see the cause at once.

## Risks

- **Latency:** one `gh` call per stop on a feature branch, about a second. Default branch and no-`gh` sessions skip it.
- **Pre-existing red:** a check that was red before the change still blocks once. The reason text allows "say why you cannot", matching `verify` ("report it, do not fix unrelated failures without asking").
- **Other harnesses:** without a stop hook only session start helps; rule text stays as it is.
