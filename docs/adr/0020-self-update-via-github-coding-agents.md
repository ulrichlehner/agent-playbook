---
status: accepted
date: 2026-12-04
---

# Self-update through GitHub coding agents when no Claude secret is set

## Context and problem

The weekly self-update (ADR 0011) runs Claude Code in GitHub Actions and needs a Claude secret. Some users have a paid GitHub Copilot plan instead, which includes coding agents (Copilot, and Claude and Codex through Agent HQ). Without a secret, the job did nothing.

## Considered options

1. Open a maintenance issue that a GitHub coding agent takes
2. Only skip without a secret
3. Require a Claude secret

## Decision

Chosen option: "Open a maintenance issue", because it uses the plan the user already pays for and needs no secret. The Claude secret stays the first path.

The workflow token (`GITHUB_TOKEN`) cannot assign an issue to a coding agent: GitHub supports only user tokens for agent tasks. So the issue is assigned by a person, with one click in the Assignees menu. An optional user token, `AGENT_ASSIGN_TOKEN`, assigns Copilot automatically. GitHub documents no API login for the Claude and Codex agents yet.

### Consequences

- Good: works with a Copilot plan and no secret. The agent opens a PR, and a person still merges.
- Good: only one issue is open at a time. A week with an open issue creates no new one.
- Bad: without `AGENT_ASSIGN_TOKEN`, a person must assign the issue each week.
- Bad: a user token in a repository secret has wider access than the workflow token.

## More information

- [Claude and Codex on GitHub (changelog)](https://github.blog/changelog/2026-02-04-claude-and-codex-are-now-available-in-public-preview-on-github/)
- [About third-party coding agents](https://docs.github.com/en/copilot/concepts/agents/about-third-party-coding-agents)
- [Use the cloud agent via the API](https://docs.github.com/en/copilot/how-tos/use-copilot-agents/cloud-agent/use-cloud-agent-via-the-api)
