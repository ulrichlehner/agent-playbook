## REMOVED Requirements

### Requirement: Migrations follow changed standards
**Reason**: Migrations cost adopting projects about a third of their pull requests while the playbook is 0.x with one adopter.
**Migration**: The installer drops the `migrated` line and removes `.agents/migrations/` and the `migrate` skill from projects.

## ADDED Requirements

### Requirement: Updates need no migrations
An update SHALL replace the managed files and need no further bookkeeping. A release that needs a step in projects SHALL name it under "After updating" in its release notes, and session start SHALL point the agent at these notes once after the update. A breaking step SHALL be marked, and the agent SHALL ask the user before it applies one.

#### Scenario: Update with a content step
- **WHEN** a project updates to a release whose notes have an "After updating" step
- **THEN** the first session after the update tells the agent to read the notes and do the step in its own PR

#### Scenario: Update from a version with migrations
- **WHEN** the installer runs in a project whose lock has a `migrated` line
- **THEN** the line, `.agents/migrations/` and the `migrate` skill are removed
