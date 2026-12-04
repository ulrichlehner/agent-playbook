---
status: accepted
date: 2026-12-04
---

# Drive the OpenSpec flow from the conversation

## Context and problem

OpenSpec ships skills and commands for each step: explore, propose, apply, archive. Users had to know the steps and type commands like `/opsx:propose`. The user wants to talk naturally and be guided, with clear choices to click (ADR 0027: simple for the user).

## Considered options

1. A playbook skill, `spec-flow`, that maps the conversation to OpenSpec phases, runs the OpenSpec skills itself, and guides with a phase line and clickable options
2. Document the OpenSpec commands for users
3. Replace OpenSpec's skills with our own

## Decision

Chosen option: "a `spec-flow` skill on top of OpenSpec", because it keeps OpenSpec as the tool and only changes who drives it.

- The agent detects the phase from what the user says and runs the matching OpenSpec skill. Users never type OpenSpec commands.
- Each phase message starts with one phase line (`Explore ✓ → Propose ● → Apply ○ → Archive ○`) and gives the result in at most 3 lines.
- At a phase change the agent offers 2-4 options with one line each, recommended first: clickable where the harness supports it (Claude Code `AskUserQuestion`), numbered elsewhere. It asks only when the answer changes the result.
- Kit rule 3 points to the skill. Migration 0007 removes manual OpenSpec commands from project docs.

### Consequences

- Good: users talk; the spec process still happens and stays recorded in `openspec/`.
- Bad: phase detection can be wrong; the options at each change let the user correct it in one click.
