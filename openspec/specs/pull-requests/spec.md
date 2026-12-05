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

### Requirement: Short and plain like a reply
A PR description SHALL be easy to take in at once, like a reply (ADR 0046). The `pr-text` check SHALL fail when Why has more than 3 lines or 60 words, What changes has more than 7 bullets, a bullet or a Checks line has more than 25 words, What changes has prose instead of bullets, or the description has more than 30 lines outside `<details>`.

#### Scenario: Long bullet
- **WHEN** a bullet under What changes has 40 words
- **THEN** the check fails and quotes the start of that bullet

### Requirement: Scannable layout
A PR description SHALL lead with bold summary lines `- **Result:**` and `- **Next:**` (and `- **Needs you:**` when the user must act) before any heading. Each bullet under What changes SHALL start with its area in bold, each line under Checks with its result in bold (Pass, Fail, Skipped, Not run), and Spec, Risk, Migration and Depends on lines SHALL sit in a Notes section (ADR 0053).

#### Scenario: Result at the end
- **WHEN** a PR puts `Result:` as plain text after the Checks section
- **THEN** the `pr-text` check fails and says the summary goes first

#### Scenario: Raw check output
- **WHEN** a line under Checks reads `` `sh scripts/check.sh` -> pass ``
- **THEN** the check fails and shows the form `- **Pass:** ...`
