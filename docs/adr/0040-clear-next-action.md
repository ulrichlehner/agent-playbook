---
status: accepted
date: 2026-12-04
---

# Every answer names the next action; open user actions are reminded

## Context and problem

Users were unsure whether playbook updates happen by themselves or need them. They do need them: the update PR needs a merge, and migrations need an OK. A required action that is mentioned once and then forgotten stalls the project silently.

## Considered options

1. Always name the next action, track open user actions, and remind once per session
2. Remind in every answer until done
3. Make updates fully automatic (auto-merge update PRs, apply migrations without asking)

## Decision

Chosen option 1, because it keeps the user in charge of changes to their project with the least noise. Option 2 is nagging. Option 3 changes project content without consent (rule 7).

- The closing block never omits "Next". It says who acts: the user or the agent.
- Act and Decide items stay in "Needs you" in `.agents/STATUS.md` until done.
- `session-start.sh` lists, once per session: a new playbook version (first session after an update), an open update PR, open "Needs you" items, a due update, and pending migrations. The agent tells the user one line each.
- Docs and the update PR say plainly what is automatic and what needs the user.

### Consequences

- Good: the user always knows what to do next, and open actions do not get lost.
- Bad: one extra line per open item at session start. Items leave the list once done.
