## Why

Every behaviour change went through a proposal and the "Build it" gate, however small, and a finished change often needed a second PR for its archive. A small request then cost two answers and two merges. The user agreed in chat on 2026-12-11 to a small-change lane and to one PR per change.

## What Changes

- **Three sizes:** fix, small change, change. A small change has hard limits and is built at once; the agent says so in one line.
- **One PR per change:** proposal, code and the archived change go into one PR. A plan PR comes first only for large work or on request.
- **Rule 3:** its last sentence names the lane.
- **Eval task 01** is the small-change task; task 12 keeps the gate.

## Impact

- Specs: `spec-flow`. Decision record 0063.
- Kit: `AGENTS.md` rule 3, `spec-flow` skill.
- README: one sentence in "Specs before code".
- Projects: no step.
