## REMOVED Requirements

### Requirement: Ask only when needed, remind until decided
**Reason**: A reminder in every session is noise, and GitHub settings are tooling outside the core.
**Migration**: The settings move to the optional guide `github-setup`; drift is asked once per set of differences.

## ADDED Requirements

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
