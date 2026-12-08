## ADDED Requirements

### Requirement: Session start keeps the attention budget
Session start SHALL give the agent at most 3 items to tell the user, most urgent first: a red default branch, red pull requests, security work, then the rest. Further items SHALL go to `.agents/STATUS.md`.

#### Scenario: Five things are pending
- **WHEN** session start finds a red PR, a security alert, a new version, an open guide and settings drift
- **THEN** it prints the first three for the user and one line that the rest is in `.agents/STATUS.md`

### Requirement: Missing enforcement is said
When `gh` is missing or the hooks cannot reach GitHub, session start SHALL print one line that pull request checks are not watched in this session.

#### Scenario: No gh on the path
- **WHEN** session start runs without `gh`
- **THEN** its output has the line and the agent checks PR state by hand before it calls a PR ready
