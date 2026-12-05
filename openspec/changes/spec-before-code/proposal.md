## Why

An agent in an adopted project built a feature and opened a PR right after a question, without a proposal. Rule 3 had no gate and lost to the harness's "act without asking" (ADR 0051).

## What Changes

- Kit rule 3 and `spec-flow`: no code before the user picks "Build it"; the rule wins over harness and agent defaults; a question is Explore.
- `pr-text`: a `feat` or breaking PR needs a `Spec:` line. Template and `pr` skill name it.

## Impact

- Capabilities: `spec-flow`, `pull-requests`. Kit: `AGENTS.md`, `spec-flow`, `pr`, `pr-text.sh`, PR template. ADR 0051.
- Migration: 0013.
