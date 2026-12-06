## MODIFIED Requirements

### Requirement: Minimal mounts
The sandbox SHALL mount only the project folder and one named volume for tool logins, unless the project enables host Docker in `devcontainer.json`.

#### Scenario: Host files stay private
- **WHEN** a tool in the sandbox lists the home folder
- **THEN** it sees only the `agent-home` volume, not the host home folder

## ADDED Requirements

### Requirement: Build context from devcontainer.json
`./agent` SHALL build the project image with the `build.context` that `.devcontainer/devcontainer.json` sets, relative to `.devcontainer/`, and SHALL refuse a context outside the project.

#### Scenario: Dockerfile copies a manifest
- **WHEN** `devcontainer.json` sets `"context": ".."` and the Dockerfile copies `lib/pyproject.toml`
- **THEN** `./agent` builds the image with the project root as context

#### Scenario: Context outside the project
- **WHEN** the context points above the project folder
- **THEN** `./agent` stops and names the setting

### Requirement: Host Docker on request
When `devcontainer.json` enables the `docker-outside-of-docker` feature and the runtime is Docker, `./agent` SHALL mount the host's Docker socket with its group and SHALL also mount the project at its host path and start there. With another runtime it SHALL stop with a message that names `AGENT_RUNTIME=docker`.

#### Scenario: Project script runs Docker
- **WHEN** a script in the sandbox runs `docker run -v "$PWD:/src" ...`
- **THEN** the host daemon mounts the project folder

#### Scenario: Feature commented out
- **WHEN** the feature line is a `//` comment
- **THEN** the sandbox has no Docker socket
