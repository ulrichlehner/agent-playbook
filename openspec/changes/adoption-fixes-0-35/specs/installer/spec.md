## ADDED Requirements

### Requirement: Codex gets the kit hooks
When Codex is a harness, the installer SHALL add `.codex/hooks.json` with the session-start and after-push hooks, or merge the missing ones into an existing file, keeping the project's own hooks.

#### Scenario: New Codex project
- **WHEN** a project installs with the codex harness and has no `.codex/hooks.json`
- **THEN** the installer adds it with both hooks and says that Codex asks once to trust them

#### Scenario: Existing Codex hooks
- **WHEN** `.codex/hooks.json` has the project's own hooks and no after-push hook
- **THEN** the update adds the after-push entry and keeps every existing entry

#### Scenario: Codex payload
- **WHEN** Codex runs `after-push.sh` after a successful `git push`, with no `CLAUDE_PROJECT_DIR`
- **THEN** the script finds the branch from the payload's `cwd` and returns the reminder as `additionalContext`
