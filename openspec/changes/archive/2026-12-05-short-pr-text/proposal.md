## Why

PR descriptions are messages to a busy person. They should read like a reply: clear structure, short plain language (ADR 0046, ADR 0049).

## What Changes

- `pr-text.sh`: limits for Why (3 lines, 60 words), What changes (7 one-line bullets, 25 words each), Checks lines (25 words) and the whole text (30 lines outside `<details>`).
- `pr` skill and template: the same limits, written like the `communicate` rules.
- Migration 0012 (not yet released) also brings the template's length hints.

## Impact

- Capabilities: `pull-requests`. Kit: `pr-text.sh`, `pr` skill, PR template, migration 0012.
