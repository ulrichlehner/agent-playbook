# communication Specification

## Purpose

Agents give the user the best overview with the fewest words (ADR 0008, ADR 0014, ADR 0046).

## Requirements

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

### Requirement: Attention budget
A message to the user SHALL contain at most 3 Act or Decide items, and no FYI items.

#### Scenario: Many open points
- **WHEN** more than 3 items need the user
- **THEN** the message shows the 3 most urgent, each with a recommended default
- **AND** the rest are listed under "Needs you" in `.agents/STATUS.md`

### Requirement: Single live overview
The agent SHALL keep `.agents/STATUS.md` current after each finished task.

#### Scenario: Where are we
- **WHEN** the user asks "where are we?"
- **THEN** the answer comes from `.agents/STATUS.md` and links it

### Requirement: Renders everywhere
A reply SHALL use only the plain Markdown subset and ASCII markers of the `communicate` skill, and stay within 15 lines and 150 words before the closing block.

#### Scenario: Raw terminal
- **WHEN** a reply is shown as raw text
- **THEN** it has no HTML, headings, nested lists, wide tables, arrows, check marks or emoji markers
- **AND** `reply-check.sh` passes on it
