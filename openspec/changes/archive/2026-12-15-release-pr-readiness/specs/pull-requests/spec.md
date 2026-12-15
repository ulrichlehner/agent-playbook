## ADDED Requirements

### Requirement: The release PR shows when it is safe to merge
Where the project adopted the guide `github-setup`, the `release-ready` workflow SHALL run after every push to the default branch and SHALL keep the open release PR a draft, with a `release-ready` status that names what it waits for, until no workflow runs on the newest default-branch commit, every check on the release PR head has finished green, and no open PR with auto-merge enabled remains. Then it SHALL mark the PR ready for review with the status "Safe to merge".

#### Scenario: Work still landing
- **WHEN** a feature PR merges and release-please is still refreshing the release PR
- **THEN** the release PR is a draft and its `release-ready` status says what is still running

#### Scenario: Checks held or running
- **WHEN** the release PR head has check runs that are queued, running or held for approval
- **THEN** the release PR stays a draft and the status names them

#### Scenario: All in and green
- **WHEN** nothing runs on the default branch, every check on the release PR passed and no auto-merge PR is open
- **THEN** the release PR is ready for review and its status says "Safe to merge"

#### Scenario: A check failed
- **WHEN** a check on the release PR head failed
- **THEN** the release PR stays a draft and the status fails with the name of the check

#### Scenario: No release PR
- **WHEN** no open release PR exists
- **THEN** the workflow changes nothing
