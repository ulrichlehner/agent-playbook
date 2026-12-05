## Why

Delegation was one soft sentence ("when your harness supports it"), so agents did most work on the main, most expensive model. The user wants the main model to plan and review, and cheaper models to do the work (ADR 0052).

## What Changes

- Kit `AGENTS.md` rule 14: right-size models. The main agent plans, decides, reviews and talks to the user; sub-agents on a cheaper model search, read, edit to a plan and run checks.
- Exceptions (one small step, no sub-agents) and escalation after two failed tries.
- README "One voice" line; ADR 0052 supersedes ADR 0032.

## Impact

- Capability: `delegation` (new). Kit: `AGENTS.md`. ADR 0052.
- Migration: none. The rule lives in the managed `AGENTS.md` block, which the update replaces; project files need no change.
