# playbook-updates Specification

## Purpose

How a playbook release reaches an adopting project, and what the user does: merge one PR, approve content updates.

## Requirements

### Requirement: Updates reach a project without user commands
A project SHALL receive each playbook release as one pull request that the user merges. The user SHALL NOT need to run an update command; the agent runs `./agent update` only when the workflow cannot finish the update.

#### Scenario: New release and a push to main
- **WHEN** a newer playbook release exists and the project's default branch receives a push
- **THEN** the `playbook-update` workflow opens or updates the PR "chore(deps): update agent-playbook to <version>"

#### Scenario: No update PR yet
- **WHEN** session start reports a newer release, no update PR is open, and the user picks "Update now"
- **THEN** the agent runs `./agent update` on a new branch and opens the PR

### Requirement: Held checks of bot PRs start without the user
Session start SHALL approve held workflow runs of open pull requests that `github-actions[bot]` opened from a branch of the same repository, and SHALL tell the user only when the approval fails.

#### Scenario: Update PR with held checks
- **WHEN** the update PR has workflow runs with status `action_required`
- **THEN** session start approves each run with the user's GitHub login
- **AND** prints nothing about it

#### Scenario: Approval refused
- **WHEN** GitHub answers the approval with an error
- **THEN** session start prints the PR link and says to click "Approve workflows to run"

#### Scenario: Fork PR
- **WHEN** a PR with held runs comes from a fork
- **THEN** session start does not approve its runs
