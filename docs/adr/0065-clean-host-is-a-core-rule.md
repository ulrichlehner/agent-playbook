---
status: accepted
date: 2026-12-21
---

# A clean host is a core rule

## Context and problem

Every tool runs in a container: the sandbox image for agents ([ADR 0016](0016-sandbox-all-agent-tools.md)) and the dev container for editors ([ADR 0035](0035-dev-container-and-editors.md)). The installer and `./agent` enforce this for the playbook's own tools. But the rule that an agent must not install tools or edit files on the user's computer lived only in the `dev-tooling` guide, which a project may not adopt. An agent without it could still suggest `brew install`, a global `npm install` or an edit to `~/.zshrc`. The user wants the host to stay clean in every project, and settled design questions by it before (Tab completion for `./agent` works only in the dev container).

## Considered options

1. A core rule in the `AGENTS.md` block: every tool in the dev container, nothing installed or changed outside the project
2. Keep it in the `dev-tooling` guide only
3. A check that detects host installs

## Decision

Chosen option: 1, because the principle already shapes the sandbox and the installer, and agents in projects without the guide should follow it too. It costs about 30 tokens per session; the "Agent sandbox" row of the block's table goes, since the rule names both paths.

- Option 2 was rejected: a project that skips the guide would get no word on the host.
- Option 3 was rejected: a script cannot see the host from inside the container, and a check outside it would itself touch the host.

### Consequences

- Good: one principle in every project, stated where every session reads it.
- Good: the `dev-tooling` guide keeps the how (Dockerfile, editor tasks, pitfalls).
- Bad: a project that truly needs a host tool (a container runtime, an editor) must say so in its own rules above the block.

## More information

Adds to ADR 0016 and ADR 0035; supersedes neither.
