## Why

The `pr` skill asks the agent to update the PR description after new commits, but a rule alone gets skipped. A PR opened in the GitHub UI is filled from the first commit message and goes stale with every push. A check beats a sentence: a hook can remind the agent at the moment the rule applies.

## What Changes

- New kit script `.agents/scripts/after-push.sh`: a Claude Code `PostToolUse` hook on Bash. After a successful `git push` it adds a reminder to bring the open PR up to date with the `pr` skill. Silent for every other command and for rejected pushes.
- Kit `.claude/settings.json` wires it; the installer merges it into an existing settings file, like the session-start hook.
- `pr` skill rule 11 names the hook.

## Impact

- Capabilities: `pull-requests`, `installer`. Kit: `.agents/scripts/after-push.sh`, `.claude/settings.json`, `pr` skill. `install.sh`.
- Migration: none. The update installs the script and merges the hook into `.claude/settings.json`; projects change nothing by hand.
