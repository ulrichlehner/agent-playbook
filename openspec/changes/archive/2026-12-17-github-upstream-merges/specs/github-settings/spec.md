## ADDED Requirements

### Requirement: Ask once whether a repo merges an upstream
`github-setup` SHALL treat a repo as possibly merging an upstream when it has an `upstream` git remote, GitHub marks it as a fork, or the default branch has merge commits. For such a repo it SHALL ask once in a terminal whether the project regularly takes over versions from another project, and SHALL record the answer in `.agents/playbook.lock`.

#### Scenario: Repo with an upstream remote
- **WHEN** the user runs `./agent github-setup` in a repo with an `upstream` remote and no recorded answer
- **THEN** it asks the question with "Yes" first and explains each answer

#### Scenario: Answer no
- **WHEN** the user answered no
- **THEN** the repo gets squash only and a linear history, as for any other repo, and the question is not asked again

#### Scenario: Update keeps the answer
- **WHEN** the playbook is updated or the user dismisses a difference
- **THEN** the recorded answer stays in `.agents/playbook.lock`

### Requirement: Upstream merges allow merge commits
With the answer yes, or the flag `--upstream-merges`, `github-setup` SHALL allow merge commits next to squash merges and SHALL NOT require a linear history. `--check` SHALL accept these settings.

#### Scenario: Upstream merges on
- **WHEN** the user answered yes and saved
- **THEN** `--check` prints nothing about merge methods or linear history, and a second run changes nothing

### Requirement: Undecided runs keep merge commits
Without a terminal, a flag or a recorded answer, `github-setup` SHALL keep the current merge-commit setting of a repo that looks like it merges an upstream, and SHALL say how to decide.

#### Scenario: Agent without a terminal
- **WHEN** an agent runs `--yes` in a repo that looks like it has an upstream, merge commits are on, and nothing is recorded
- **THEN** merge commits stay on and the output says how to decide
