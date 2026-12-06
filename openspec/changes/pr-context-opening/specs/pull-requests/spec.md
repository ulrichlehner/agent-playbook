## MODIFIED Requirements

### Requirement: PR text is checked
Every PR that a person or agent opens SHALL pass the `pr-text` check: a Conventional Commit title of at most 72 characters, an opening context paragraph, the summary lines `Result:` and `Next:`, and the sections What changes and Checks filled in. Template hints in HTML comments SHALL NOT count as content.

#### Scenario: Empty template
- **WHEN** a PR is opened in the GitHub UI with the unfilled template
- **THEN** the `pr-text` check fails and names the missing context paragraph and each empty section

#### Scenario: Text fixed
- **WHEN** the author fills in the description
- **THEN** the check runs again on the edit, without a new push

#### Scenario: Bot PR
- **WHEN** Dependabot or the release workflow opens a PR
- **THEN** the check is skipped

### Requirement: Short and plain like a reply
A PR description SHALL be easy to take in at once, like a reply (ADR 0046). The `pr-text` check SHALL fail when the context paragraph has more than 3 lines or 60 words, What changes has more than 7 bullets, a bullet or a Checks line has more than 25 words, What changes has prose instead of bullets, or the description has more than 30 lines outside `<details>`.

#### Scenario: Long bullet
- **WHEN** a bullet under What changes has 40 words
- **THEN** the check fails and quotes the start of that bullet

### Requirement: Scannable layout
After the context paragraph, a PR description SHALL have bold summary lines `- **Result:**` and `- **Next:**` (and `- **Needs you:**` when the user must act) before any heading. Each bullet under What changes SHALL start with its area in bold, each line under Checks with its result in bold (Pass, Fail, Skipped, Not run), and Spec, Risk, Migration and Depends on lines SHALL sit in a Notes section (ADR 0055).

#### Scenario: Result at the end
- **WHEN** a PR puts `Result:` as plain text after the Checks section
- **THEN** the `pr-text` check fails and says the summary goes first, after the context paragraph

#### Scenario: Raw check output
- **WHEN** a line under Checks reads `` `sh scripts/check.sh` -> pass ``
- **THEN** the check fails and shows the form `- **Pass:** ...`

## ADDED Requirements

### Requirement: Context paragraph first
A PR description SHALL open with a prose paragraph of 1-3 sentences (12-60 words, max 3 lines) that tells a reader with no context what the PR is for and why: the problem or goal and the area it touches. It SHALL come before the summary lines and replaces the `## Why` section (ADR 0055). HTML comments and a fully italic byline line before it do not count.

#### Scenario: Description starts with the summary
- **WHEN** a PR description starts with `- **Result:**`
- **THEN** the `pr-text` check fails and asks for a context paragraph first

#### Scenario: Harness byline
- **WHEN** a description starts with an attribution comment and an italic "_Requested by ..._" line, then the context paragraph
- **THEN** the check passes

#### Scenario: One-word opener
- **WHEN** the opening paragraph is "Fixes login."
- **THEN** the check fails because the paragraph has fewer than 12 words
