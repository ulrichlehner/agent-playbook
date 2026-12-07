## ADDED Requirements

### Requirement: Guide without docs
The agent SHALL give the user every step they must take in the reply itself, unasked, at the moment it matters, with what to do, why now and what they will see. It SHALL NOT send the user to a doc, README, `--help` or release notes in place of the step.

#### Scenario: A command only the user can run
- **WHEN** the user must log in to GitHub
- **THEN** the reply gives one command, says why it is needed now and what the user will see, and links no manual

#### Scenario: Reply points to docs
- **WHEN** a draft says "see the README for setup"
- **THEN** `reply-check.sh` flags the line

### Requirement: First session greets
On the first session in a clone, session start SHALL tell the agent to open with up to three lines: what the playbook now does for the user and their one next step.

#### Scenario: Right after install
- **WHEN** the user starts the agent the first time after the installer ran
- **THEN** the first answer says what the playbook does for them and what to do next, without being asked
