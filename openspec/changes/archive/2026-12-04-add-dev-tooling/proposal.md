## Why

Projects had no place for their own dev tools, so these ended up on the host. Editors had no shared run and debug setup, and the container shell was plain bash that lost its history on every rebuild (ADR 0035).

## What Changes

- Each release publishes the sandbox image to GHCR. The kit adds `.devcontainer/Dockerfile`, which builds FROM it; the installer sets the tag.
- `./agent` builds `.devcontainer/Dockerfile`, and builds the base image locally when it cannot pull it.
- The image gets zsh with Starship, autosuggestions, syntax highlighting, fzf and the Catppuccin Mocha theme. History lives in `.devcontainer/.history/` in the project.
- The kit adds matching VS Code and Zed configs, and `editor-check.sh` (run in `playbook-check`).
- Kit rule 9: every dev tool goes in `.devcontainer/Dockerfile`. Migration 0004.

## Impact

- New capability: `dev-environment`.
- Kit files: `agent`, `.agents/sandbox/*`, `.devcontainer/*`, `.vscode/*`, `.zed/*`, `editor-check.sh`, `playbook-check.yml`, `AGENTS.md`.
- `install.sh`, release workflow, CI, README, `docs/helpers.md`.
