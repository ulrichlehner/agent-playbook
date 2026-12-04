---
status: accepted
date: 2026-12-04
---

# Run all agent tools in one sandbox image

The dev container part is superseded by [ADR 0035](0035-dev-container-and-editors.md): projects build `.devcontainer/Dockerfile` FROM the published sandbox image.

## Context and problem

Agent tools (Claude Code, Codex, opencode, OpenSpec, Node.js) installed on the host spread files, versions and credentials over the machine, and agents can read and change anything the user can. The user wants nothing on the host, with the least effort for the developer. A fresh Mac has no container runtime: neither Docker nor Apple `container` ships with macOS.

## Considered options

1. One container image as the single source of truth, started by a small `./agent` launcher that prefers Apple `container` and falls back to Docker or Podman; the same image is the devcontainer for Codespaces
2. Docker only (Docker Desktop or similar)
3. Install tools on the host with a version manager (mise, asdf)
4. Native OS sandboxes of each harness (Seatbelt, Landlock) without containers
5. Cloud only (Codespaces)

## Decision

Chosen option: "One container image as the single source of truth, started by `./agent`", because it isolates tools and credentials from the host, works the same on every runtime, and needs one install at most.

- **Apple `container` first on macOS.** It is open source from Apple, runs each container in its own lightweight VM (stronger isolation than one shared VM), and installs with one signed package. It needs Apple silicon and macOS 26 (macOS 15 works without network isolation).
- **Docker or Podman as fallback** for Linux, Intel Macs and existing setups. OrbStack and other Docker-compatible apps work through the `docker` CLI but are not tested.
- **No runtime found:** `./agent` offers to install Apple `container` after one confirmation, or points to Codespaces.
- **Mounts:** only the project folder (`/work`) and one named volume (`agent-home`) for tool logins. No host home folder, SSH keys or config files are mounted. Git name and email are passed as environment variables.
- **Pinned versions** of every tool as build arguments in `.agents/sandbox/Dockerfile`. The weekly self-update bumps them by PR. The image tag is a hash of the Dockerfile, so a change triggers one rebuild.
- **Base image** from the AWS public mirror of the Docker official images, to avoid Docker Hub pull limits.

### Consequences

- Good: no tool, Node.js version or credential on the host; one image for local and cloud; versions are reproducible.
- Good: native harness sandboxes still work inside the container as a second layer.
- Bad: first start builds the image (a few minutes) and Apple `container` downloads a Linux kernel once.
- Bad: the user needs a container runtime or Codespaces. The installer itself still needs `sh`, `curl` and `tar`, which macOS and Linux include.
- Bad: tools inside the sandbox cannot use host-only credentials (SSH agent, keychain). Use `GH_TOKEN` or log in once inside the sandbox; the login stays in the `agent-home` volume.

## More information

- [apple/container](https://github.com/apple/container)
- [Dev Containers specification](https://containers.dev)
- Supersedes nothing. Extends ADR 0005: OpenSpec now runs in the sandbox, pinned, instead of `npx ...@latest` on the host.
