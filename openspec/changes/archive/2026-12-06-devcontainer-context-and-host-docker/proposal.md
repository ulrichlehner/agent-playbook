## Why

Projects whose dev container sets a wider build context or uses the host's Docker work in editors, but `./agent` cannot build or run them (ADR 0050).

## What Changes

- `./agent` builds the project image with `build.context` from `devcontainer.json`, inside the project only.
- `./agent` gives the sandbox the host's Docker when `devcontainer.json` enables `docker-outside-of-docker` (Docker runtime): socket, its group, and the project at its host path.
- `./agent doctor` shows both. The kit Dockerfile names how to add the Docker CLI.

## Impact

- Capabilities: `sandbox`. Kit: `agent`, `.devcontainer/Dockerfile` comments. ADR 0050.
- Migration: none - opt-in; nothing changes for projects without these settings.
