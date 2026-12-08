## MODIFIED Requirements

### Requirement: Ready check without hooks or GraphQL
`before-stop.sh --check [<number>...]` SHALL exit non-zero while any given PR (by default the current branch's PR) has a failed or running check or a merge conflict (`mergeable_state` dirty), and the `pr` and `verify` skills SHALL name it as the step before calling a PR ready. The hook, the check and the session-start list SHALL use only the REST API.

#### Scenario: Cloud session above the repo
- **WHEN** the session starts in a folder above the repo, so the repo's hooks never run, and `gh pr` is refused
- **THEN** `before-stop.sh --check` still names the failed check and exits 1

#### Scenario: Merge conflict
- **WHEN** another PR merges first and the agent's PR now conflicts with the base branch
- **THEN** the stop hook, `--check` and the session-start list report the conflict, and the agent merges the base and resolves it before it calls the PR ready

## ADDED Requirements

### Requirement: No conditional ready
A reply SHALL NOT call a PR ready on a condition such as "once CI finishes". The agent SHALL run `before-stop.sh --check` for every PR the reply calls ready; while a check runs, the reply says the PR is not ready yet and names the check.

#### Scenario: Reply names two PRs
- **WHEN** the agent reports on PR 122 and PR 123 and a check of PR 122 still runs
- **THEN** `before-stop.sh --check 122 123` exits 1 and names the running check
- **AND** the reply says PR 122 is not ready yet and names that check, instead of "ready once CI finishes"

