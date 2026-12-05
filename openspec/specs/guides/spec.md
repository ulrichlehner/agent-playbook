# guides Specification

## Purpose

A small core applies to every project. Testing, UI design, maintenance, CI speed and dev tooling are optional guides that a project adopts by choice, so they never block an update (ADR 0047).

## Requirements

### Requirement: Guides do nothing until adopted
A guide that is open or declined SHALL add no pending migration, no CI check and no session-start work.

#### Scenario: Project without a UI
- **WHEN** a project declines the `ui-design` guide
- **THEN** no UI migration is pending and `guides.sh --check` runs no UI check
- **AND** a playbook update does not wait on UI work

### Requirement: Offers are never missed
Session start SHALL list every open guide in every session until the user adopts or declines it. The agent SHALL offer them in its first answer as one multi-select question, with the harness's question tool where it has one, else as a numbered list.

#### Scenario: User says "not now"
- **WHEN** the user picks no answer for a guide
- **THEN** the guide stays open
- **AND** the next session offers it again

#### Scenario: Plain terminal
- **WHEN** the user runs `./agent guides` in a terminal
- **THEN** each open guide is shown with what it brings, and the user answers adopt, never or later

### Requirement: Choices survive updates
Guide choices SHALL be kept as `guide <name> <state>` lines in `.agents/playbook.lock`, and the installer SHALL keep them.

#### Scenario: Update after a choice
- **WHEN** the playbook is updated in a project that declined a guide
- **THEN** the lock still records the guide as declined

### Requirement: Adopted guides are checked
The check of every adopted guide SHALL run in CI. A migration with `guide: <name>` SHALL apply only where that guide is adopted.

#### Scenario: Adopted testing guide
- **WHEN** the testing guide is adopted and a PR removes the `## Tests` section
- **THEN** `playbook-check` fails

### Requirement: New versions are announced with what they bring
While a newer playbook release exists, session start SHALL show it in every session, with up to 5 lines from its release notes, until the project updates.

#### Scenario: Two releases behind
- **WHEN** the project is on 0.22.0 and 0.24.0 is the latest
- **THEN** session start names 0.24.0 and the points of 0.23.0 and 0.24.0
