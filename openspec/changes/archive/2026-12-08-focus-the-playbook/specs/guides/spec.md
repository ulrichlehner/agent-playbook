## REMOVED Requirements

### Requirement: Offers are never missed
**Reason**: An offer in every session breaks the attention budget of three items.
**Migration**: Guides are offered once (see the added requirement); `./agent guides` still lists open guides.

## ADDED Requirements

### Requirement: Guides are offered once
Session start SHALL list open guides for the agent to offer only once per project, and again only for a guide that a later release adds. The offer SHALL be one multi-select question. `./agent guides` SHALL still show every open guide.

#### Scenario: User says "not now"
- **WHEN** the user picks no answer for a guide
- **THEN** the guide stays open and the next session does not offer it again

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

## MODIFIED Requirements

### Requirement: New versions are announced with what they bring
While a newer playbook release exists, session start SHALL show it once per release, with up to 3 lines from its release notes. Later sessions SHALL NOT repeat it until a newer release exists.

#### Scenario: Two releases behind
- **WHEN** the project is on 0.22.0 and 0.24.0 is the latest
- **THEN** session start names 0.24.0 and the points of 0.23.0 and 0.24.0, once

#### Scenario: Next session, no newer release
- **WHEN** the user did not update and no newer release exists
- **THEN** session start prints nothing about versions

### Requirement: Adopted guides are checked
The check of every adopted guide SHALL run in CI.

#### Scenario: Adopted testing guide
- **WHEN** the testing guide is adopted and a PR removes the `## Tests` section
- **THEN** `playbook-check` fails
