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
