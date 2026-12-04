---
status: accepted
date: 2026-12-04
---

# Scope: instructions for agents, not new tooling

## Context and problem

The playbook grew helpers: a sandbox launcher, model tiers, roles, setup scripts. The goal is narrower: make coding agents work the way the user wants, with the best possible instructions. Tools for running agents (harness sub-agents, fleet managers, sandboxes, CI) already exist and improve fast. Building our own competes with them and adds maintenance.

## Considered options

1. Instructions and skills first; reuse existing tools; helpers stay optional
2. Grow into an agent runtime and fleet manager

## Decision

Chosen option: "Instructions and skills first", because the value is in how agents plan, communicate, decide and prove work. Reused tools get better without us.

In scope:

- How specs are written and used (OpenSpec).
- How agents communicate with the user (attention, closing block, status).
- How decisions are recorded (ADRs).
- Conventions: commits, versions, PRs, review comments, branches, GitHub settings.
- How work is proven done (checks).

Non-goals:

- Fleet orchestration, scheduling or monitoring of many agents. The harness runs sub-agents; the playbook only says which role and tier fits.
- A custom agent runtime or harness.
- Our own tool where an existing one does the job. Prefer upstream tools and link to them.

Helpers (sandbox launcher, `github-setup`, `tidy`, self-update) stay, but are optional. A new helper needs a reason that no existing tool covers.

### Consequences

- Good: a smaller surface to maintain; the playbook stays harness agnostic.
- Good: a clear test for new proposals: "is this an instruction, or a tool someone else already built?"
- Bad: some features depend on what each harness offers.

## More information

Related: ADR 0006 (single orchestrator), 0007 (model tiers), 0016 (sandbox). They stay accepted; this ADR limits how far they grow.
