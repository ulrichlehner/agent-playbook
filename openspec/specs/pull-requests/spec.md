# pull-requests Specification

## Purpose

PR titles and descriptions that a reviewer understands in one minute, checked on GitHub (ADR 0049).

## Requirements

### Requirement: PR text is checked
Every PR that a person or agent opens SHALL pass the `pr-text` check: a Conventional Commit title of at most 72 characters, and the sections Why, What changes and Checks and the closing lines `Result:` and `Next:` filled in. Template hints in HTML comments SHALL NOT count as content.

#### Scenario: Empty template
- **WHEN** a PR is opened in the GitHub UI with the unfilled template
- **THEN** the `pr-text` check fails and names each empty section

#### Scenario: Text fixed
- **WHEN** the author fills in the description
- **THEN** the check runs again on the edit, without a new push

#### Scenario: Bot PR
- **WHEN** Dependabot or the release workflow opens a PR
- **THEN** the check is skipped

### Requirement: Required on GitHub
`github-setup` SHALL make `pr-text` a required check when the workflow exists.

#### Scenario: Setup
- **WHEN** the user runs `./agent github-setup` in a project with `.github/workflows/pr-text.yml`
- **THEN** the plan lists `pr-text` among the required checks

### Requirement: Steps and risk for the reviewer
The PR template SHALL offer a "How to check" section for changes people see, and the `pr` skill SHALL ask for a `Risk: ...; undo: ...` line on risky changes.

#### Scenario: Visible change
- **WHEN** an agent opens a PR that changes what users see
- **THEN** "How to check" lists numbered steps with where, what to do and what should happen
