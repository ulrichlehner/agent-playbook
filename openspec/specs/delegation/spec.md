# delegation Specification

## Purpose

Delegation to sub-agents is advice, not a rule, and stays only where an eval shows that it saves tokens (ADR 0061). At 0.47.0 the eval showed no saving, so the kit has no tip.

## Requirements

### Requirement: Delegation is advice, kept only where measured
The playbook SHALL NOT state delegation as an always-loaded rule and SHALL NOT word it as a request of the user. It SHALL keep delegation as a tip in a skill only while the eval baseline shows that it saves tokens at equal task success.

#### Scenario: Baseline shows a saving
- **WHEN** the eval shows fewer tokens with the tip and the same success
- **THEN** the `spec-flow` skill keeps a short tip: give searches and check runs to a cheaper sub-agent where the harness offers one

#### Scenario: Baseline shows no saving
- **WHEN** the eval shows no saving
- **THEN** the tip is removed and the harness default applies

#### Scenario: Harness asks before sub-agents start
- **WHEN** the harness starts sub-agents only on the user's request
- **THEN** the playbook text does not claim that the user asked
