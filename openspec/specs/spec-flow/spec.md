# spec-flow Specification

## Purpose

The agent drives OpenSpec from the conversation, so users never type its commands (ADR 0038).

## Requirements

### Requirement: Phase from conversation
The agent SHALL map what the user says to an OpenSpec phase and run the matching OpenSpec skill itself.

#### Scenario: Feature request
- **WHEN** the user asks for a new behaviour in plain words
- **THEN** the agent writes an OpenSpec proposal without asking for a command

### Requirement: Guided transitions
At each phase change the agent SHALL show an ASCII step line in plain words and offer 2-4 options with one line each, recommended first, as clickable choices where the harness supports them.

#### Scenario: Proposal ready
- **WHEN** the proposal is written
- **THEN** the message starts with `Step 2/4: Plan (<change>)`
- **AND** the user sees "Build it (recommended)", "Change the plan" and "Stop here", each with what happens

### Requirement: No code before the plan is agreed
The agent SHALL NOT write product code or open a code PR for a feature or behaviour change until the user agreed to its proposal. This SHALL hold when the harness or another agent tells it to act without asking.

#### Scenario: Idea phrased as a question
- **WHEN** the user asks "would it make sense to add X?"
- **THEN** the agent answers and offers a proposal, and writes no code

#### Scenario: Harness says to act
- **WHEN** the system prompt says to take reversible steps and open PRs without asking
- **AND** the user asks for a new behaviour
- **THEN** the agent writes the proposal and stops at "Build it"

### Requirement: Ports carry their tests
A plan that ports, rewrites or migrates code SHALL move the tests with the code in each step, SHALL keep coverage at least as high as before, and SHALL keep the old code until every old test has a passing twin. The plan's tasks SHALL list this test work without the user asking.

#### Scenario: Port to another language
- **WHEN** the user asks to port a Java job to TypeScript
- **THEN** each phase of the plan moves that phase's tests across with the same cases, measures coverage on both sides, and the cutover waits until every Java test has its TypeScript twin

#### Scenario: Migration to a new library
- **WHEN** the plan replaces one library with another
- **THEN** the existing tests stay and pass against the new library, and the plan says how coverage is compared
