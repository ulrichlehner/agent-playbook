---
status: accepted
date: 2026-12-04
---

# One dev container for agents and editors

## Context and problem

ADR 0016 put every agent tool in one sandbox image, and the dev container reused that image as is. Projects still need their own tools (compilers, linters, databases), and nothing said where these go, so they ended up on the host. Editors had no shared run and debug setup, and the shell in the container was plain bash with history lost on every rebuild.

## Considered options

1. Publish the sandbox image; each project builds `.devcontainer/Dockerfile` FROM it and adds its tools there
2. Dev container features for project tools on top of the sandbox image
3. Keep project tools on the host and use the container only for agents

## Decision

Chosen option: "Publish the sandbox image and build FROM it", because one Dockerfile per project holds every tool, works in every runtime and editor, and is plain Docker that every agent knows.

- **Image.** Each release publishes `ghcr.io/ulrichlehner/agent-playbook/devcontainer:<version>` (named `agent-playbook-sandbox` before ADR 0037) for amd64 and arm64. The installer sets that tag in the project's `FROM` line. `./agent` builds the same `.devcontainer/Dockerfile`, and builds the base image locally when it cannot pull it.
- **Mandatory.** Every dev tool goes in `.devcontainer/Dockerfile`, never on the host (kit rule 9).
- **Editors.** VS Code and Zed get native configs with the same names: `.vscode/tasks.json` and `.zed/tasks.json`, `.vscode/launch.json` and `.zed/debug.json`. `editor-check.sh` fails when the names differ. Zed reads `.vscode/launch.json` when `.zed/debug.json` is empty. Editors need Docker or Podman; Apple `container` works only for `./agent`.
- **Shell.** zsh with Starship, autosuggestions, syntax highlighting, fzf and the Catppuccin Mocha theme. No framework, so a shell starts fast. History lives in `.devcontainer/.history/` in the project (gitignored), so it survives a rebuild and a deleted volume. Personal tweaks go in dotfiles or `.devcontainer/zshrc.local`.

### Consequences

- Good: one place for every tool; the same environment for agents, editors and CI; no host installs.
- Good: a fast shell with history that outlives the container.
- Bad: the image must be published before a release is usable without a local build. The fallback build covers offline use and new versions.
- Bad: the GHCR package must be public once, a manual step for the repo owner.

- Made optional by ADR 0047: this standard is now a guide that a project adopts by choice.
