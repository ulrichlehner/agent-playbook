## Why

Agent tools installed on the host spread versions, files and credentials over the machine. The user wants every agent dependency in a sandbox, with the least effort for the developer (ADR 0016).

## What Changes

- Add `.agents/sandbox/Dockerfile` to the kit: one image with pinned Claude Code, Codex, opencode, OpenSpec and Node.js.
- Add `./ap` to the kit: starts tools in the sandbox with Apple `container`, Docker or Podman; offers to install Apple `container` when no runtime exists.
- Add `.devcontainer/devcontainer.json` to the kit: the same image for Codespaces and VS Code.
- The installer runs `openspec init` inside the sandbox instead of `npx ...@latest` on the host.
- CI builds the image and runs every tool.

## Impact

- New capability: `sandbox`.
- Kit files: `ap`, `.agents/sandbox/Dockerfile`, `.devcontainer/devcontainer.json`.
- `install.sh`, `scripts/check.sh`, CI workflow, `docs/maintenance.md`, README.
