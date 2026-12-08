# change-process Specification

## Purpose

How the playbook itself changes: what proof a new rule or guide needs, how PRs and releases are batched (ADR 0061).

## Requirements

### Requirement: A new rule needs repeated evidence
A new core rule, core skill or core check SHALL be planned only when the slip it answers was seen at least three times or in two projects, or when an eval task fails without it. A single slip SHALL stay an open issue.

#### Scenario: One slip in one session
- **WHEN** an agent in a project reports a slip that was seen once
- **THEN** the report stays open as an issue and no change is planned

#### Scenario: Third sighting
- **WHEN** the same slip is reported a third time
- **THEN** the agent offers the user a plan for a fix

### Requirement: A new guide needs a setup in use
A new guide SHALL be planned only for a setup that is in use in at least two projects. A guide MAY bring workflows, scripts and repository settings.

#### Scenario: Setup used in two projects
- **WHEN** the user asks for a guide for a setup that two of their projects already use
- **THEN** the agent plans the guide

#### Scenario: Untried idea
- **WHEN** the user asks for a guide for a setup no project uses yet
- **THEN** the agent offers to try it in one project first

### Requirement: Growth is frozen until the baseline exists
Until the eval baseline is committed, the repo SHALL accept only bug fixes, removals and the work of this change.

#### Scenario: Idea for a new guide during the freeze
- **WHEN** the user asks for a new guide before the baseline exists
- **THEN** the agent records it as an issue and says when it can be planned

### Requirement: One pull request per change, one release per week
A change whose plan the user agreed to in chat SHALL be one pull request that holds plan and build. Releases SHALL go out once a week, or at once for a fix that a project waits for.

#### Scenario: Small agreed change
- **WHEN** the user picks "Build it" in chat
- **THEN** the agent opens one PR with the OpenSpec files and the build

#### Scenario: Three merges in a day
- **WHEN** three feature PRs merge on one day
- **THEN** the release PR stays open and collects them until the weekly release
