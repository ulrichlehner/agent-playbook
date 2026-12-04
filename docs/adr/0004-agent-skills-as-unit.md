---
status: accepted
date: 2026-12-04
---

# Package workflows as Agent Skills

## Context and problem

Workflows (orchestrate, ADR, verify, retro) must work in several harnesses without copies in each format.

## Considered options

1. Agent Skills (SKILL.md) in `.agents/skills/`
2. Harness-specific slash commands
3. Long sections in AGENTS.md

## Decision

Chosen option: "Agent Skills (SKILL.md) in `.agents/skills/`", because agent Skills is an open standard under the Agentic AI Foundation. Codex and opencode read `.agents/skills/` directly; Claude Code reads `.claude/skills/`, which the installer fills with links.

### Consequences

- Good: one copy, progressive disclosure, portable.
- Bad: Claude Code needs the link step.

## More information

[Agent Skills](https://agentskills.io), [Codex skills](https://learn.chatgpt.com/docs/build-skills), [opencode skills](https://opencode.ai/docs/skills)
