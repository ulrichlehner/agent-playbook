## ADDED Requirements

### Requirement: UX rules
The agent SHALL follow the UX rules in the guide (`ux.md`) for every change that users see or touch, and SHALL run its check before it reports a UI change as done.

#### Scenario: New control
- **WHEN** the agent adds a button, link or other control
- **THEN** it answers visibly within 100 ms on touch and keyboard, and the report says this was checked in the browser

#### Scenario: Motion or loading feedback
- **WHEN** the agent adds an animation, transition or progress indicator
- **THEN** it verifies it in slowed frames and with waits just over each delay, and under reduced motion the view is complete
