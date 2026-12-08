# testing Specification

## Purpose

Agents write tests at the right level with each change and run them in the dev container (ADR 0041).

These requirements apply where the project adopted the guide (see `guides`, ADR 0047).

## Requirements

### Requirement: Tests with each change
The agent SHALL write tests with every behaviour change. Each OpenSpec scenario SHALL have at least one test.

#### Scenario: Apply a change
- **WHEN** the agent applies an OpenSpec change with three scenarios
- **THEN** the change adds at least three tests, one per scenario

### Requirement: Test first for bug fixes
For a bug fix, the agent SHALL first write a test that fails because of the bug, then fix the code.

#### Scenario: Fix a bug
- **WHEN** the user reports a bug
- **THEN** the agent shows a failing test before the fix and a passing test after it

### Requirement: Tests run in the dev container
Tests SHALL run only in the dev container: through `./agent`, an editor task, or CI in the same image.

#### Scenario: Missing test tool
- **WHEN** a test needs a tool that the dev container lacks
- **THEN** the agent adds it to `.devcontainer/Dockerfile`, not to the host

### Requirement: One command per level
The project `AGENTS.md` SHALL list one test command per level in a `## Tests` section. VS Code and Zed SHALL offer the same test tasks.

#### Scenario: Project that adopted the guide
- **WHEN** the project adopted the `testing` guide
- **THEN** `AGENTS.md` has a `## Tests` section and `editor-check.sh` passes
