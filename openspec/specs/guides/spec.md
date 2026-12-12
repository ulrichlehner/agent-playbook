# guides Specification

## Purpose

A small core applies to every project. Testing, UI design, maintenance, CI speed and dev tooling are optional guides that a project adopts by choice, so they never block an update (ADR 0047).

## Requirements

### Requirement: Guides do nothing until adopted
A guide that is open or declined SHALL add no pending step, no CI check and no session-start work.

#### Scenario: Project without a UI
- **WHEN** a project declines the `ui-design` guide
- **THEN** no UI step is pending and `guides.sh --check` runs no UI check
- **AND** a playbook update does not wait on UI work

### Requirement: Choices survive updates
Guide choices SHALL be kept as `guide <name> <state>` lines in `.agents/playbook.lock`, and the installer SHALL keep them.

#### Scenario: Update after a choice
- **WHEN** the playbook is updated in a project that declined a guide
- **THEN** the lock still records the guide as declined

### Requirement: Adopted guides are checked
The check of every adopted guide SHALL run in CI.

#### Scenario: Adopted testing guide
- **WHEN** the testing guide is adopted and a PR removes the `## Tests` section
- **THEN** `playbook-check` fails

### Requirement: New versions are announced with what they bring
While a newer playbook release exists and no update PR is open, session start SHALL show it once per release and clone, with up to 3 lines from its release notes, during the release's first 7 days. Later sessions in that clone SHALL NOT repeat it until a newer release exists.

#### Scenario: Two releases behind
- **WHEN** the project is on 0.22.0 and 0.24.0 is the latest
- **THEN** session start names 0.24.0 and the points of 0.23.0 and 0.24.0, once

#### Scenario: Next session, no newer release
- **WHEN** the user did not update and no newer release exists
- **THEN** session start prints nothing about versions

### Requirement: Guides are offered once
The installer SHALL record guides nobody decided on as offered, with the time the offer ends (7 days later). Session start SHALL list them for the agent to offer once per clone until that time, and again only for a guide that a later release adds. The offer SHALL be one multi-select question. `./agent guides` SHALL still show every undecided guide.

#### Scenario: User says "not now"
- **WHEN** the user picks no answer for a guide
- **THEN** the guide stays undecided and the next session in that clone does not offer it again

#### Scenario: A week later
- **WHEN** a session starts in a fresh clone more than 7 days after the installer recorded the offer
- **THEN** session start offers no guide

#### Scenario: A release adds a guide
- **WHEN** an update brings a guide the project has not seen
- **THEN** the next session offers that guide once

### Requirement: Guides hold the opinionated setups
The core SHALL hold only how the agent works. A setup that brings workflows, scripts or repository settings SHALL be a guide, with a check, and SHALL be installed only where the project adopted it.

#### Scenario: Core-only project
- **WHEN** a project adopted no guide
- **THEN** it has no playbook workflow that changes repository settings or merges a pull request

### Requirement: One answer adopts the full set
At adoption the agent SHALL ask one question with the options "The full set (recommended)", "Let me pick" and "Core only". `./agent guides` SHALL offer the same.

#### Scenario: The full set
- **WHEN** the user picks "The full set"
- **THEN** every guide that fits the project is adopted and set up, and no guide is offered later
