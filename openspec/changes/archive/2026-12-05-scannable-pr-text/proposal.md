## Why

PR descriptions had the right sections but were hard to scan: the result came last as plain text, checks read as raw command output, and Migration hid inside Why (ADR 0052).

## What Changes

- Template: bold summary (Result, Needs you, Next) first; bold area per change; bold result per check; a Notes section.
- `pr-text.sh` enforces that layout and keeps the length limits.
- `pr` skill, spec-flow line, maintenance doc, this repo's migration check read the new labels. Migration 0013's check accepts the bold Spec line.

## Impact

- Capabilities: `pull-requests`. Kit: template, `pr-text.sh`, `pr` and `spec-flow` skills, migrations 0013 and 0014.
