---
status: accepted
date: 2026-12-04
---

# Testing standard: three levels, written with the change, run in the dev container

## Context and problem

The playbook told agents to prove "done" with checks (ADR 0010), but it did not say which tests to write, when, or where they run. Agents wrote tests after the code, or not at all. Bug fixes came without a test that showed the bug. Tests ran on the host with tools that the dev container did not have.

## Considered options

1. A stack-agnostic `testing` skill: three levels, tests with each change, test first for bug fixes, dev container only, same commands in editors and CI
2. Prescribe one tool set per stack (for example Vitest and Playwright for TypeScript)
3. Leave testing to each project

## Decision

Chosen option 1, because it gives every agent the same rules without choosing tools for the project. Option 2 goes stale and does not fit every stack. Option 3 is the gap this ADR closes.

- **Levels.** Unit (most), integration (some, with real local services), end-to-end (few, the critical flows). Test each rule at the lowest level that can prove it.
- **When.** Every OpenSpec scenario gets a test during apply. A bug fix starts with a failing test. A refactor keeps the tests unchanged.
- **Where.** Tests run only in the dev container (ADR 0035): through `./agent`, an editor task, or CI in the same image.
- **Commands.** The project `AGENTS.md` lists one command per level in a `## Tests` section. VS Code and Zed have the same test tasks and a `Tests (debug)` config.
- **Gate.** CI runs the tests on every PR as a required check.
- **Tools.** The stack's standard runner, Testcontainers or Compose for integration, Playwright for browser end-to-end. Never a custom framework.
- Migration 0008 brings adopted projects to this standard.

### Consequences

- Good: agents know which test to write and when; bug fixes come with proof; local, editor and CI runs agree.
- Good: no tool choice is forced on the project.
- Bad: projects without tests need a first setup (migration 0008). Projects with no code write `none - <reason>`.

- Made optional by ADR 0047: this standard is now a guide that a project adopts by choice.
