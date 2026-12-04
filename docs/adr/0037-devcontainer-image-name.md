---
status: accepted
date: 2026-12-04
---

# Name the published image agent-playbook/devcontainer

## Context and problem

ADR 0035 published the base image as `ghcr.io/ulrichlehner/agent-playbook-sandbox`. Its role is the base of every project's dev container; `./agent` is only one way to start it. "Sandbox" undersold that, and the name did not show that the image belongs to the playbook repo.

## Considered options

1. `ghcr.io/ulrichlehner/agent-playbook/devcontainer`
2. Keep `agent-playbook-sandbox`

## Decision

Chosen option: "agent-playbook/devcontainer", because it names the role, and the nested path ties the package to the repo.

- The release workflow publishes `ghcr.io/<repo>/devcontainer:<version>`, linked to the repo by the `org.opencontainers.image.source` label.
- The installer rewrites an old `FROM ...agent-playbook-sandbox:` line to the new name. Migration 0006 covers a customized line.
- Local images are named `agent-playbook-devcontainer`. `./agent uninstall` removes old and new names.
- The source folder `.agents/sandbox/` keeps its name, to avoid churn in projects.

### Consequences

- Good: the name says what the image is for.
- Bad: the v0.16.0 image stays under the old name; it can be deleted once nothing uses it.
