# communication Specification

## Purpose

Agents give the user the best overview with the fewest words (ADR 0008, ADR 0014).

## Requirements

### Requirement: Closing block
Every answer to the user SHALL end with the closing block defined in the `communicate` skill.

#### Scenario: Task finished
- **WHEN** the orchestrator reports a finished task
- **THEN** the message ends with `Result`, and with `Needs you`, `Next` and `Links` where they apply

### Requirement: Attention budget
A message to the user SHALL contain at most 3 Act or Decide items, and no FYI items.

#### Scenario: Many open points
- **WHEN** more than 3 items need the user
- **THEN** the message shows the 3 most urgent, each with a recommended default
- **AND** the rest are listed under "Needs you" in `.agents/STATUS.md`

### Requirement: Single live overview
The orchestrator SHALL keep `.agents/STATUS.md` current after each sub-agent report.

#### Scenario: Where are we
- **WHEN** the user asks "where are we?"
- **THEN** the answer comes from `.agents/STATUS.md` and links it
