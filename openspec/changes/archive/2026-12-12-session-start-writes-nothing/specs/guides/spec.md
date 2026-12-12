## MODIFIED Requirements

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
