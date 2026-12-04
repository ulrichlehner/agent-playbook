## ADDED Requirements

### Requirement: Phase from conversation
The agent SHALL map what the user says to an OpenSpec phase and run the matching OpenSpec skill itself.

#### Scenario: Feature request
- **WHEN** the user asks for a new behaviour in plain words
- **THEN** the agent writes an OpenSpec proposal without asking for a command

### Requirement: Guided transitions
At each phase change the agent SHALL show a phase line and offer 2-4 options with one line each, recommended first, as clickable choices where the harness supports them.

#### Scenario: Proposal ready
- **WHEN** the proposal is written
- **THEN** the user sees "Build it (recommended)", "Change the plan" and "Stop here", each with what happens
