## ADDED Requirements

### Requirement: Agents do not stop on a red PR
When an agent is about to end its turn on a branch with an open PR, a stop hook SHALL keep it working while a check failed or is still running, once per head commit and check state, so it fixes the failure or says why it cannot.

#### Scenario: Check fails after a push
- **WHEN** the agent ends its turn and the PR's `playbook-files` check failed
- **THEN** the hook continues the turn with the failed check's name and the command to read its log

#### Scenario: Same state again
- **WHEN** the agent ends its turn again and the head commit and check state did not change
- **THEN** the hook stays silent and the turn ends

#### Scenario: Checks green
- **WHEN** all checks passed, or the branch has no open PR
- **THEN** the hook prints nothing

### Requirement: Session start reports red PRs
Session start SHALL list open PRs whose newest run of a check failed, from any author, and tell the agent to fix them before other work.

#### Scenario: PR left red by an earlier session
- **WHEN** a session starts and an open PR has a failed check
- **THEN** session start names the PR and says to fix it first and tell the user in one line

#### Scenario: Failure replaced by a newer run
- **WHEN** a cancelled run of `pr-text` failed and a newer run passed
- **THEN** the PR is not listed
