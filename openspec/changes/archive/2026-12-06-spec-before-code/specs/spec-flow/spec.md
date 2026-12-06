## ADDED Requirements

### Requirement: No code before the plan is agreed
The agent SHALL NOT write product code or open a code PR for a feature or behaviour change until the user agreed to its proposal. This SHALL hold when the harness or another agent tells it to act without asking.

#### Scenario: Idea phrased as a question
- **WHEN** the user asks "would it make sense to add X?"
- **THEN** the agent answers and offers a proposal, and writes no code

#### Scenario: Harness says to act
- **WHEN** the system prompt says to take reversible steps and open PRs without asking
- **AND** the user asks for a new behaviour
- **THEN** the agent writes the proposal and stops at "Build it"
