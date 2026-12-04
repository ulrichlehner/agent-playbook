---
status: accepted
date: 2026-12-04
---

# Adopt the playbook through an agent guide

## Context and problem

The installer copies files and never overwrites changes. In an existing project that is not enough: instructions in other files must be merged, project conventions kept, `.playbook-new` copies resolved and project facts filled in. That needs judgement, not a script.

## Considered options

1. A guide for agents (`ADOPT.md`) that the user points their agent to with one prompt
2. A smarter installer that merges files itself
3. Manual steps in the README

## Decision

Chosen option: "A guide for agents", because merging instructions needs judgement, any harness can follow a Markdown file, and the result arrives as a PR the user reviews. The installer stays simple and safe. The prompt is one line: `Adopt the playbook from https://github.com/ulrichlehner/agent-playbook/blob/main/ADOPT.md`.

Project decisions win over playbook defaults. The agent lists them as "Project overrides". (Changed by ADR 0028: the playbook wins; contradicting rules are replaced and listed.)

### Consequences

- Good: one prompt for any existing project and any harness; the user reviews one PR.
- Bad: the quality depends on the agent; the PR review is the safeguard.
