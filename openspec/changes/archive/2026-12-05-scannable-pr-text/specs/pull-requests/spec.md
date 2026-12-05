## ADDED Requirements

### Requirement: Scannable layout
A PR description SHALL lead with bold summary lines `- **Result:**` and `- **Next:**` (and `- **Needs you:**` when the user must act) before any heading. Each bullet under What changes SHALL start with its area in bold, each line under Checks with its result in bold (Pass, Fail, Skipped, Not run), and Spec, Risk, Migration and Depends on lines SHALL sit in a Notes section (ADR 0053).

#### Scenario: Result at the end
- **WHEN** a PR puts `Result:` as plain text after the Checks section
- **THEN** the `pr-text` check fails and says the summary goes first

#### Scenario: Raw check output
- **WHEN** a line under Checks reads `` `sh scripts/check.sh` -> pass ``
- **THEN** the check fails and shows the form `- **Pass:** ...`
