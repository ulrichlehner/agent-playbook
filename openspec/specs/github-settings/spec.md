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

### Requirement: Ask only when needed, remind until decided
Session start SHALL ask the user to apply the settings only when the check found differences that are not dismissed, and SHALL ask again every session until the user applies them or dismisses them. Updates, the update PR and migrations SHALL NOT ask for `github-setup` on their own.

#### Scenario: Differences found
- **WHEN** the check found differences and no matching dismissal is recorded
- **THEN** the agent's first answer offers "Apply now (recommended)" and "Don't ask again"

#### Scenario: User ignores the offer
- **WHEN** the user neither applies nor dismisses
- **THEN** the next session offers it again

### Requirement: Record a dismissal
`github-setup --dismiss` SHALL record the current differences in `.agents/playbook.lock`. Session start SHALL stay silent while the differences match that record, and SHALL ask again when they change.

#### Scenario: New difference after a dismissal
- **WHEN** the user dismissed the differences and later a new CI job is not required
- **THEN** session start offers `github-setup` again
