## Why

Agent replies looked dense in a desktop chat and repeated the next step three times. They must read well in every harness, including a raw terminal (ADR 0046).

## What Changes

- `communicate` skill: a plain Markdown subset, a size budget, ASCII markers, and one closing block as a list without "Result".
- `reply-check.sh` reports breaks of these rules; `scripts/check.sh` and eval 07 use it.
- `spec-flow` skill: ASCII step line in plain words, no repeated question, no list of internal files.

## Impact

- Capabilities: `communication`, `spec-flow`. Kit: two skills, rule 2 in `AGENTS.md`. README, ADR 0046, evals.
- Migration: none. The change is in managed kit files; project content needs no edit.
