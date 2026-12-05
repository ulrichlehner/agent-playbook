## MODIFIED Requirements

### Requirement: Guided transitions
At each phase change the agent SHALL show an ASCII step line in plain words and offer 2-4 options with one line each, recommended first, as clickable choices where the harness supports them.

#### Scenario: Proposal ready
- **WHEN** the proposal is written
- **THEN** the message starts with `Step 2/4: Plan (<change>)`
- **AND** the user sees "Build it (recommended)", "Change the plan" and "Stop here", each with what happens
