# delegation Specification

## Purpose

The main model plans, decides and reviews; sub-agents on cheaper models do the work (ADR 0052).

## Requirements

### Requirement: The main model plans, cheaper sub-agents work
The main agent SHALL plan, decide, review and talk to the user. It SHALL give searches, reading, edits that follow a clear plan, and check runs to sub-agents on a cheaper model when the harness has sub-agents.

#### Scenario: Search across the code
- **WHEN** the agent must find where a function is used in many files
- **THEN** a sub-agent on a cheaper model searches and reports the places in a few lines

#### Scenario: One small step
- **WHEN** the work is one small step, such as reading one known file
- **THEN** the main agent does it itself

#### Scenario: Cheap model fails
- **WHEN** a sub-agent fails the same task twice
- **THEN** the task goes to the next stronger model
