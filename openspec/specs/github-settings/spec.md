# github-settings Specification

## Purpose

Agents ask the user to apply the GitHub repo standard only when the live settings differ from it, and remind until the user applies or dismisses them (ADR 0018, ADR 0040).

## Requirements

### Requirement: Detect GitHub settings drift
`github-setup --check` SHALL compare the live repo with the settings `github-setup` would save and print one line per difference. It SHALL change nothing, and SHALL print nothing when the repo matches or a setting cannot be read.

#### Scenario: Repo matches the standard
- **WHEN** merge settings, Actions token, ruleset and security match the plan
- **THEN** the check prints nothing and session start says nothing about GitHub settings

#### Scenario: A CI job is not required
- **WHEN** a CI job ran on recent PRs but is not a required check
- **THEN** the check prints a line naming the job

#### Scenario: No admin rights
- **WHEN** the login cannot read the rulesets or security settings
- **THEN** those areas are skipped and not reported as differences

### Requirement: Record a dismissal
`github-setup --dismiss` SHALL record the current differences in `.agents/playbook.lock`. Session start SHALL stay silent while the differences match that record, and SHALL ask again when they change.

#### Scenario: New difference after a dismissal
- **WHEN** the user dismissed the differences and later a new CI job is not required
- **THEN** session start offers `github-setup` again

### Requirement: GitHub settings are an optional guide
The ruleset, required checks, `github-setup`, Dependabot auto-merge and the `pr-dependencies`, `pr-conflicts` and `review-replies` workflows SHALL be installed only where the project adopted the guide `github-setup`. The core SHALL install no workflow that changes repository settings or merges a pull request.

#### Scenario: New project, guide open
- **WHEN** the installer runs in a project that did not adopt `github-setup`
- **THEN** it adds `pr-text`, `secret-scan`, `playbook-check` and `playbook-update` only

#### Scenario: Project that already has the ruleset
- **WHEN** an update reaches a project whose ruleset matches the standard
- **THEN** the guide is kept as adopted without a question

### Requirement: Drift is asked once
Where the guide is adopted, session start SHALL ask the user to apply differing settings once per set of differences, and SHALL NOT ask again until the differences change.

#### Scenario: User ignores the offer
- **WHEN** the user neither applies nor dismisses
- **THEN** the item goes to "Needs you" in `.agents/STATUS.md` and the next session does not offer it in the first answer
