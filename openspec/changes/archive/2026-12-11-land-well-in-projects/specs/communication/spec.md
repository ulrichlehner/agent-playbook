## ADDED Requirements

### Requirement: Session start is fast and works without GraphQL
Session start SHALL run its GitHub lookups side by side and SHALL use the REST API only, so it works in sessions that refuse GraphQL. Kit scripts SHALL NOT call `gh pr`, `gh issue`, `gh repo` or `gh run`. Where only GraphQL can do a step (resolve a review thread), the script SHALL do the rest and say what it could not do.

#### Scenario: Session without GraphQL
- **WHEN** session start runs where `gh pr list` is refused
- **THEN** it still names the unfinished update PR, the PRs a bot opened and the Dependabot PRs

#### Scenario: Reply where threads cannot be resolved
- **WHEN** `threads.sh done` runs in a session without GraphQL
- **THEN** it posts the reply and says that the thread stays open

### Requirement: A stale status file is flagged
Session start SHALL flag `.agents/STATUS.md` when 5 or more commits came after its last change, or when at least one commit came after it and it is a week old. The agent that finishes an update PR SHALL refresh the file in that commit.

#### Scenario: Only bot updates since adoption
- **WHEN** the status file last changed ten days ago and one update PR merged since
- **THEN** session start tells the agent to refresh the file in its next change

