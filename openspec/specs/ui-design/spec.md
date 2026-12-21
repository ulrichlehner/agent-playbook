# ui-design Specification

## Purpose

Projects with a user interface stay consistent and accessible, and existing UIs change only with the user's OK (ADR 0043).

These requirements apply where the project adopted the guide (see `guides`, ADR 0047).

## Requirements

### Requirement: Tokens before components
In a project with a user interface, the agent SHALL write a design brief and a full design token set before it builds the first component, and components SHALL use semantic tokens instead of raw values.

#### Scenario: New UI
- **WHEN** the user asks for the first screen of a new project
- **THEN** the agent writes `docs/design-system.md` and the token source first, and the screen uses only tokens

### Requirement: Measured accessibility
The agent SHALL check WCAG 2.2 AA contrast for every theme and every interactive state, and SHALL verify UI work in a real browser at phone and desktop width before it reports done.

#### Scenario: UI change reported
- **WHEN** the agent reports a UI change as done
- **THEN** the report names the checks that ran and the screenshots taken per width and theme

### Requirement: No silent visual change
The agent SHALL NOT change what users of an existing UI see without the user's OK. It SHALL audit read-only first, show each visible step with its impact, and apply each agreed step in its own PR with before and after screenshots.

#### Scenario: Adopting the standard
- **WHEN** a project with a UI adopts the `ui-design` guide
- **THEN** it writes only the brief and the audit, and the user picks which visible steps to apply

### Requirement: UX rules
The agent SHALL follow the UX rules in the guide (`ux.md`) for every change that users see or touch, and SHALL run its check before it reports a UI change as done.

#### Scenario: New control
- **WHEN** the agent adds a button, link or other control
- **THEN** it answers visibly within 100 ms on touch and keyboard, and the report says this was checked in the browser

#### Scenario: Motion or loading feedback
- **WHEN** the agent adds an animation, transition or progress indicator
- **THEN** it verifies it in slowed frames and with waits just over each delay, and under reduced motion the view is complete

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

### Requirement: Pitfall check by part
In a project that adopted the `ui-design` guide, the agent SHALL read the sections of `pitfalls.md` for the parts its change touches before it builds, SHALL run the matching groups of the pitfall check in `checklist.md` before it reports, and SHALL name those groups in the report.

#### Scenario: Change to a header
- **WHEN** the agent changes a fixed header or a menu
- **THEN** it runs the group "Header, menu, dialog, toast", and the report names the group and says whether a real phone was used

#### Scenario: Second failed fix
- **WHEN** a second fix for the same defect did not hold
- **THEN** the agent stops patching, names the mechanism, and proves it before the next fix

### Requirement: No undefined custom properties
`undefined-vars.sh DIR...` SHALL list each `var(--name)` without a fallback whose name is set nowhere in the given folders, and exit 1 if it finds any. Names set in CSS, in a style attribute, with `@property`, in quotes in script, or built at run time from a fixed start SHALL pass, and so SHALL a line with a `token-ok` comment.

#### Scenario: Component copied from another project
- **WHEN** a copied component uses `var(--radius-3)` and the project has no such token
- **THEN** `undefined-vars.sh src` prints the file, line and name, and exits 1
