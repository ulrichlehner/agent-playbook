## ADDED Requirements

### Requirement: Tab completion for ./agent
The container shell SHALL complete the first word after `./agent` with its commands, read from the header of `./agent`, so there is one list. Nothing on the host SHALL change for it.

#### Scenario: Partial command
- **WHEN** the user types `./agent gith` and Tab in the dev container shell
- **THEN** the shell completes `github-setup`

#### Scenario: New command
- **WHEN** a release adds a command to the header of `./agent`
- **THEN** Tab lists it without another change
