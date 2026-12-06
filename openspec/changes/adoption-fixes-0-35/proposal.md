## Why

Updating a private website repo to 0.35 showed three gaps (issue #140). The after-push reminder only reaches Claude Code, though Codex reads the same hook payload. The PR dependency check fails with a 404 when a PR depends on a private repo in another organization, so a valid PR stays red. And this repo's own check builds the brand assets in a Python venv on the host, against the rule that tools live in the dev container.

## What Changes

- **Codex hooks:** the kit ships `.codex/hooks.json` with the after-push and session-start hooks. The installer adds or merges it when Codex is a harness. `after-push.sh` finds the project from the payload's `cwd`, not only from `CLAUDE_PROJECT_DIR`.
- **PR dependencies:** a small kit script replaces the third-party `dependencies-action`. It reads the same "Depends on" forms. A dependency in another repo that the token cannot see is skipped with a notice that asks the reviewer to check it; one in the same repo that is not found still fails.
- **Brand build:** `brand/build.sh` runs only inside a container or CI. On the host it runs itself through `./agent`. The check skips the step, with a note, when neither works.

## Impact

- Capabilities: `pull-requests`, `installer`, `dev-environment`.
- Kit: `.codex/hooks.json` (new), `.agents/scripts/after-push.sh`, `.agents/scripts/pr-dependencies.sh` (new), `.github/workflows/pr-dependencies.yml`, `pr` skill. `install.sh`. This repo only: `brand/build.sh`, `scripts/check.sh`.
- Migration: none. The update installs the files and merges the hooks; projects change nothing by hand. Codex asks once to trust the new project hooks (`/hooks`).
