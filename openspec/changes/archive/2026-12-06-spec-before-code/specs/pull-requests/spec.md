## ADDED Requirements

### Requirement: Feature PRs name their spec
The `pr-text` check SHALL fail a PR whose title is `feat` or breaking unless the body has a line `Spec: openspec/changes/<name>` or `Spec: none - <reason>`.

#### Scenario: Feature without spec
- **WHEN** a PR titled `feat: add x` has no `Spec:` line
- **THEN** `pr-text` fails and names the missing line

#### Scenario: Fix
- **WHEN** a PR titled `fix: repair x` has no `Spec:` line
- **THEN** `pr-text` passes
