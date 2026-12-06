# Dev container image

`ghcr.io/ulrichlehner/agent-playbook/devcontainer` is the base image for projects that use the Agent Playbook. Each project's `.devcontainer/Dockerfile` builds `FROM` it and adds its own tools.

> **Work in progress.** Version 0.x: the image contents can change between releases, sometimes in breaking ways. Read the release notes before you update.

## What is inside

- Debian 12 with Node.js 26.
- Agent tools: Claude Code, Codex, opencode, OpenSpec.
- GitHub CLI and gitleaks (secret scan).
- zsh with completion, suggestions, highlighting, fzf and Starship.
- A non-root user `node`, with the host user's ids on Linux and 1000 with Docker on macOS, as in VS Code.

All versions are pinned. The source is [`kit/.agents/sandbox/`](../kit/.agents/sandbox/Dockerfile).

## How to use it

You do not pull it by hand. The playbook installer writes the `FROM` line with the playbook version, and `./agent update` moves it to a new release.

```dockerfile
FROM ghcr.io/ulrichlehner/agent-playbook/devcontainer:<version>
```

- **Tags:** one per playbook release (for example `0.24.0`), and `latest`. Use the version tag.
- **Platforms:** linux/amd64 and linux/arm64.
- **License:** MIT.

## Project settings in devcontainer.json

`./agent` reads two settings from `.devcontainer/devcontainer.json`, so editors and agents use the same container ([ADR 0050](adr/0050-sandbox-follows-devcontainer-json.md)):

- **Build context:** `"build": { "context": ".." }` lets the Dockerfile copy files from the project, for example dependency manifests. The context must stay inside the project.
- **Host Docker:** the `docker-outside-of-docker` feature gives the sandbox the host's Docker, for scripts that run their tools with Docker. Add the CLI with `COPY --from=docker:cli /usr/local/bin/docker /usr/local/bin/docker`. It works with the Docker runtime only.

`./agent doctor` shows both.

More: [Optional helpers](helpers.md#dev-container-and-editors), [ADR 0035](adr/0035-dev-container-and-editors.md).
