---
status: accepted
date: 2026-12-04
---

# Use upstream OpenSpec for changes

## Context and problem

Feature work needs an agreed spec before code. OpenSpec already provides specs, change proposals, tasks and archive for 30+ tools.

## Considered options

1. Upstream OpenSpec CLI, installed by `openspec init`
2. Fork OpenSpec into the kit
3. Own spec format

## Decision

Chosen option: "Upstream OpenSpec CLI, installed by `openspec init`", because upstream stays current without our effort. Its skills already live in `.agents/skills/`, like ours.

### Consequences

- Good: no maintenance of a fork; users get upstream fixes.
- Bad: needs Node.js 22+; upstream changes can break the kit, so the weekly self-update checks releases.

## More information

[OpenSpec](https://github.com/Fission-AI/OpenSpec)
