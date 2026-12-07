---
status: accepted
date: 2026-12-07
---

# The user never needs the docs

## Context and problem

ADR 0027 keeps the user's work simple: automate, hide the mechanics, ask only for real decisions. ADR 0040 reminds open steps until done, and ADR 0048 makes the commands a user runs interactive. None of them says that the agent must bring the guidance to the user. Some paths still relied on the user's own reading: installer steps that showed once in a terminal, a phrase the user had to remember to start, and a README that asked them to read release notes.

## Considered options

1. One core rule sentence, the details in the `communicate` skill, a reply check and fixes for each path that relied on reading
2. A new skill for onboarding and guidance
3. Better docs

## Decision

Chosen option 1, because the duty applies to every reply, so it belongs in the always-loaded rules and the reply skill, not in a skill that loads on demand. Better docs would still ask the user to read.

- Rule 1: the user never needs docs or commands; the agent guides them unasked when a step matters: what to do and why.
- `communicate`: each step says what, why now and what the user will see. A doc link is only an extra, never the step. `reply-check.sh` flags replies that send the user to docs.
- Every step the user owes is written to "Needs you" in `.agents/STATUS.md`, including the installer's, so session start reminds it until done.
- The first session in a clone opens with what the playbook does for the user and their next step.
- Docs stay as references for the curious, never a step in a flow.

### Consequences

- Good: a user can adopt and use the playbook without opening a doc.
- Bad: more unasked lines in replies. The `communicate` limits still cap them.
- Bad: the reply check is a heuristic; it warns on drafts and gates nothing in CI.

## More information

Extends [ADR 0027](0027-simple-for-the-user.md). Plan: `openspec/changes/guide-without-docs`.
