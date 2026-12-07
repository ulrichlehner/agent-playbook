## ADDED Requirements

### Requirement: Spacing shows grouping
In a project that adopted the `ui-design` guide, the agent SHALL space UI from one scale of role tokens so that space inside a group is smaller than space between groups, a heading or label sits closer to what it introduces than to what comes before it, and no element touches another.

#### Scenario: New section with a heading
- **WHEN** the agent adds a heading above a group of cards
- **THEN** the space above the heading is at least twice the space below it, and the gap between cards is larger than each card's padding

#### Scenario: Raw spacing value
- **WHEN** a component sets `margin: 13px` outside the token source without a `token-ok` comment
- **THEN** `literals.sh` lists the line and exits 1

### Requirement: Spacing is inspected visually
Before it reports UI work as done, the agent SHALL inspect spacing in screenshots at phone and desktop width in every theme, with and without a spacing overlay, and SHALL run the spacing self-check and `spacing-check.js`.

#### Scenario: UI work reported
- **WHEN** the agent reports a UI change as done
- **THEN** the report names the spacing screenshots per width and theme, the `spacing-check.js` findings, and which findings it accepted and why
