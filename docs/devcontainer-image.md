# Dev container image

`ghcr.io/ulrichlehner/agent-playbook/devcontainer` is the base image for projects that use the Agent Playbook. Each project's `.devcontainer/Dockerfile` builds `FROM` it and adds its own tools.

> **Work in progress.** Version 0.x: the image contents can change between releases, sometimes in breaking ways. Read the release notes before you update.

## What is inside

- Debian 12 with Node.js 26.
- Agent tools: Claude Code, Codex, opencode, OpenSpec.
- GitHub CLI and gitleaks (secret scan).
- zsh with completion, suggestions, highlighting, fzf and Starship.
- A non-root user `node`, with the host user's ids.

All versions are pinned. The source is [`kit/.agents/sandbox/`](../kit/.agents/sandbox/Dockerfile).

## How to use it

You do not pull it by hand. The playbook installer writes the `FROM` line with the playbook version, and `./agent update` moves it to a new release.

```dockerfile
FROM ghcr.io/ulrichlehner/agent-playbook/devcontainer:<version>
```

- **Tags:** one per playbook release (for example `0.24.0`), and `latest`. Use the version tag.
- **Platforms:** linux/amd64 and linux/arm64.
- **License:** MIT.

More: [Optional helpers](helpers.md#dev-container-and-editors), [ADR 0035](adr/0035-dev-container-and-editors.md).
