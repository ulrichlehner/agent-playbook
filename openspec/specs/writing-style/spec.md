# writing-style Specification

## Purpose

Text that people read sounds human, not like an LLM, and a check finds the common tells (ADR 0054).

## Requirements

### Requirement: Text for people does not read like an LLM wrote it
Agents SHALL write docs, READMEs, site copy, blog posts, release notes, commit and PR text without the typical LLM tells listed in the `write-docs` skill: em-dashes, filler openers and closers, stock LLM words, "not just X, but Y" contrasts, reflexive lists of three, stacked hedges, vague quantities, heavy bold, emoji markers, teasers.

#### Scenario: Agent writes a README section
- **WHEN** the agent writes or changes reader-facing text
- **THEN** the text has none of the listed tells
- **AND** it uses a period, comma, colon or parentheses where an LLM would use an em-dash

### Requirement: Dashes are checked
`docs-check.sh` and `pr-text.sh` SHALL fail on an em-dash (U+2014) or an en-dash (U+2013) with spaces around it in prose. Code blocks and inline code do not count. An en-dash in a range such as 3–5 passes.

#### Scenario: Em-dash in a doc
- **WHEN** `docs/setup.md` has a sentence with an em-dash
- **THEN** `docs-check.sh` prints the file and line and exits 1

#### Scenario: Range
- **WHEN** a doc says "takes 3–5 minutes"
- **THEN** `docs-check.sh` passes
