## MODIFIED Requirements

### Requirement: Closing block
Every answer to the user SHALL start with the result and end with one closing block: a blank line, `---`, then a list with "Needs you", "Next" and "Links", each at most once, "Next" always.

#### Scenario: Task finished
- **WHEN** the agent reports a finished task
- **THEN** the first sentence states the result
- **AND** the message ends with `Next`, and with `Needs you` and `Links` where they apply
- **AND** nothing follows the closing block

#### Scenario: Clickable choice
- **WHEN** the agent offers clickable options
- **THEN** "Needs you" names the choice once, with the recommended option
- **AND** the question is not asked again as a sentence

## ADDED Requirements

### Requirement: Renders everywhere
A reply SHALL use only the plain Markdown subset and ASCII markers of the `communicate` skill, and stay within 15 lines and 150 words before the closing block.

#### Scenario: Raw terminal
- **WHEN** a reply is shown as raw text
- **THEN** it has no HTML, headings, nested lists, wide tables, arrows, check marks or emoji markers
- **AND** `reply-check.sh` passes on it
