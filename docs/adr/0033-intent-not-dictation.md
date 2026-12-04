---
status: accepted
date: 2026-12-04
---

# Treat user input as intent, not dictation

## Context and problem

A user talks to an agent the way they talk to a colleague: quickly and informally. Agents sometimes copied the user's words straight into docs, or followed a request literally when a better result was clear. The user expects the agent to make the best of what they said.

## Considered options

1. A rule in `AGENTS.md` and the `communicate` skill: understand the intent, write in your own words, use exact text only when the user asks for it
2. No rule

## Decision

Chosen option: "A rule", because the failure happened in practice, and one sentence that is always loaded prevents it.

- Docs, code and messages use the agent's own words and the project's standards.
- If a literal reading gives a worse result, the agent serves the intent and says so in one line.
- Explicit rules and exact text from the user are used as given.

### Consequences

- Good: better docs and code from informal requests.
- Bad: the agent can misread the intent. Saying what it chose in one line makes that visible.
