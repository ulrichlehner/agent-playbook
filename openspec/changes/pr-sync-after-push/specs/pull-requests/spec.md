## ADDED Requirements

### Requirement: Reminder after a push
In Claude Code, a `PostToolUse` hook SHALL remind the agent after each successful `git push` to bring the branch's open PR title and description up to date with the `pr` skill. It SHALL stay silent for other commands and for rejected pushes, and SHALL NOT ask the agent to open a PR.

#### Scenario: Push to a branch with a PR
- **WHEN** the agent runs `git push` and the push succeeds
- **THEN** the hook adds a reminder to update the open PR to the agent's context

#### Scenario: Output mentions push
- **WHEN** the agent runs another command whose output contains "git push"
- **THEN** the hook prints nothing

#### Scenario: Rejected push
- **WHEN** the push is rejected or there was nothing to push
- **THEN** the hook prints nothing
