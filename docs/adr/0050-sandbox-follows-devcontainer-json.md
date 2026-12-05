---
status: accepted
date: 2026-12-05
---

# The sandbox follows devcontainer.json for build context and host Docker

## Context and problem

`./agent` built `.devcontainer/Dockerfile` with `.devcontainer/` as the build context, and mounted only the project and the login volume (ADR 0016, ADR 0035). Editors read the same Dockerfile through `devcontainer.json`, where projects often set two things:

- `"build": { "context": ".." }`, so the Dockerfile can copy dependency manifests (`pyproject.toml`, `package.json`) and install them in the image.
- The `docker-outside-of-docker` feature, so project scripts that run their tools with Docker work inside the container.

With either, the dev container worked in the editor but `./agent` could not build or run it. Projects had to choose between their dev container and the playbook sandbox.

## Considered options

1. `./agent` reads both settings from `devcontainer.json`
2. A separate playbook setting, for example in `.agents/playbook.lock`
3. Keep the sandbox minimal; projects move manifests and Docker-based scripts elsewhere

## Decision

Chosen option: "`./agent` reads both settings from `devcontainer.json`", because the project declares them once, in the file every dev container tool already reads, and editors and `./agent` then build and run the same container.

- **Build context.** `build.context` in `devcontainer.json`, relative to `.devcontainer/`, is the build context of the project image. It must stay inside the project. Default: `.devcontainer/`. The image tag hash includes `devcontainer.json`.
- **Host Docker.** If `devcontainer.json` enables the `docker-outside-of-docker` feature, `./agent` mounts the host's Docker socket, adds its group, and also mounts the project at its host path and starts there. So `docker run -v "$PWD:..."` in a project script names a path the host daemon knows. The project Dockerfile installs the Docker CLI. Docker runtime only; other runtimes stop with a clear message.
- **Opt-in.** Without these settings nothing changes: the minimal mounts of ADR 0016 stay the default.
- `./agent doctor` shows the build context and whether host Docker is on.

### Consequences

- Good: a project keeps one dev container for editors and agents, including repos with Docker-based tooling.
- Good: no new setting to learn; JSONC comment lines are ignored.
- Bad: with host Docker on, the agent controls the host's Docker daemon, which is root-level access to the host. The project chose it in `devcontainer.json`, the same as editors already grant.
- Bad: a project path with spaces cannot use host Docker.

## More information

Amends ADR 0016 (mounts) and ADR 0035 (build). No migration: nothing changes for projects without these settings.
