## ADDED Requirements

### Requirement: The cost of a whole task is measured
`docs/footprint.md` SHALL show the tokens of one whole small feature (eval task 01), with and without the kit, taken from the latest eval baseline.

#### Scenario: New baseline
- **WHEN** a baseline run finishes
- **THEN** `docs/footprint.md` shows its task cost and the date
