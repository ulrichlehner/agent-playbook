## ADDED Requirements

### Requirement: Short and plain like a reply
A PR description SHALL be easy to take in at once, like a reply (ADR 0046). The `pr-text` check SHALL fail when Why has more than 3 lines or 60 words, What changes has more than 7 bullets, a bullet or a Checks line has more than 25 words, What changes has prose instead of bullets, or the description has more than 30 lines outside `<details>`.

#### Scenario: Long bullet
- **WHEN** a bullet under What changes has 40 words
- **THEN** the check fails and quotes the start of that bullet
