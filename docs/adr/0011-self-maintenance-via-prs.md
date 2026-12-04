---
status: accepted
date: 2026-12-04
---

# Self-maintain through scheduled PRs

## Context and problem

The tools the playbook builds on change monthly. The user does not want to depend on a local machine.

## Considered options

1. Weekly GitHub Action runs an agent that opens a PR
2. Manual updates
3. Bot that commits directly to main

## Decision

Chosen option: "Weekly GitHub Action runs an agent that opens a PR", because gitHub runs it without a local machine. A PR keeps the human in control. Setup is one secret.

### Consequences

- Good: stays current with no local setup.
- Bad: costs tokens each week; needs `CLAUDE_CODE_OAUTH_TOKEN` or `ANTHROPIC_API_KEY`.

## More information

[Claude Code GitHub Actions](https://code.claude.com/docs/en/github-actions)
