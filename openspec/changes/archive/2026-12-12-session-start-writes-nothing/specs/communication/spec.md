## MODIFIED Requirements

### Requirement: Closing block
Every answer to the user SHALL start with the result and end with one closing block: a blank line, `---`, then a list with "Needs you", "Next" and "Links", each at most once, "Next" always. The playbook block in `AGENTS.md` SHALL show the `---` line and the form of the list lines, so an agent that did not load the `communicate` skill writes the same block.

#### Scenario: Task finished
- **WHEN** the agent reports a finished task
- **THEN** the first sentence states the result
- **AND** the message ends with `Next`, and with `Needs you` and `Links` where they apply
- **AND** nothing follows the closing block

#### Scenario: Clickable choice
- **WHEN** the agent offers clickable options
- **THEN** "Needs you" names the choice once, with the recommended option
