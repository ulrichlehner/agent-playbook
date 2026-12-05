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
- **WHEN** migration 0009 runs in a project with a UI
- **THEN** it writes only the brief and the audit, and the user picks which visible steps to apply

### Requirement: UX rules
The agent SHALL follow the UX rules in the guide (`ux.md`) for every change that users see or touch, and SHALL run its check before it reports a UI change as done.

#### Scenario: New control
- **WHEN** the agent adds a button, link or other control
- **THEN** it answers visibly within 100 ms on touch and keyboard, and the report says this was checked in the browser

#### Scenario: Motion or loading feedback
- **WHEN** the agent adds an animation, transition or progress indicator
- **THEN** it verifies it in slowed frames and with waits just over each delay, and under reduced motion the view is complete
