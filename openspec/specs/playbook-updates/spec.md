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

### Requirement: An update PR stays safe to merge
The playbook SHALL keep every script that the workflows of its last release call, SHALL change workflow files only with a stated reason, and SHALL have the agent catch up when an update was merged before its workflow files were written.

#### Scenario: Update merged before an agent finished it
- **WHEN** the bot's update could not write workflow files and the PR was merged like that
- **THEN** the lock holds the line `workflows behind`
- **AND** session start tells the agent to run the update and open a PR

#### Scenario: Update finished
- **WHEN** an install writes the workflow files
- **THEN** the lock has no `workflows behind` line

#### Scenario: A script that old workflows call is removed
- **WHEN** a change in the playbook repository removes a script that a workflow of the last release calls
- **THEN** the playbook's checks fail

#### Scenario: A workflow file changes without a reason
- **WHEN** a pull request in the playbook repository changes a kit workflow file and its description has no `Workflows:` line
- **THEN** the `repo-text` check fails

### Requirement: Dependabot leaves managed workflows alone
The kit's Dependabot file SHALL exclude every workflow file the playbook manages.

#### Scenario: New kit workflow
- **WHEN** the kit gains a workflow file that the exclude list does not name
- **THEN** the playbook's checks fail
