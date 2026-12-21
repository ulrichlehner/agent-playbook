# sandbox Specification

## Purpose

All agent tools run in one container image, so nothing is installed on the host (ADR 0016).

## Requirements

### Requirement: No agent tools on the host
All agent tools SHALL run inside the sandbox image. The installer and `./agent` SHALL NOT install Node.js packages on the host.

#### Scenario: Start Claude Code
- **WHEN** the user runs `./agent` in a project with the kit
- **THEN** Claude Code starts inside the sandbox with the project mounted at `/work`

### Requirement: Agents keep the host clean
The `AGENTS.md` block SHALL tell agents in every project, with or without the `dev-tooling` guide, to run every tool in the dev container, to add a missing tool to `.devcontainer/`, and never to install or change anything outside the project (ADR 0065).

#### Scenario: A tool is missing
- **WHEN** an agent needs a tool the dev container lacks
- **THEN** it adds the tool to `.devcontainer/` and rebuilds, and installs nothing on the user's computer

#### Scenario: A host setting would help
- **WHEN** a change could edit a file outside the project, such as a shell profile
- **THEN** the agent makes it in the dev container instead, or asks the user

### Requirement: Runtime selection
`./agent` SHALL use Apple `container` on macOS when it is installed, else Docker, else Podman. `AGENT_RUNTIME` SHALL override the choice.

#### Scenario: Fresh Mac
- **WHEN** no runtime is installed on an Apple silicon Mac
- **THEN** `./agent` offers to install Apple `container` after one confirmation
- **AND** if the user declines, it names Codespaces as the no-install option

### Requirement: Minimal mounts
The sandbox SHALL mount only the project folder and one named volume for tool logins, unless the project enables host Docker in `devcontainer.json`.

#### Scenario: Host files stay private
- **WHEN** a tool in the sandbox lists the home folder
- **THEN** it sees only the `agent-home` volume, not the host home folder

### Requirement: Pinned versions
The sandbox image SHALL pin every tool version where Dependabot can update it (`package.json`, image tags and digests), and the image tag SHALL change when the sandbox files change.

#### Scenario: Version bump
- **WHEN** Dependabot changes a version in the sandbox files
- **THEN** the next `./agent` run builds a new image once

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

### Requirement: GitHub over HTTPS with the gh login
The sandbox image SHALL send `git@github.com:` and `ssh://git@github.com/` remotes over HTTPS and SHALL use `gh auth git-credential` as the first credential helper for `https://github.com`, so git reaches GitHub without a host SSH agent.

#### Scenario: Zed dev container
- **WHEN** gh is logged in (login volume or `GH_TOKEN`) and the editor forwards no SSH agent
- **THEN** `git pull` on a `git@github.com` remote succeeds

### Requirement: GitHub login token outlives the session
While the sandbox's git is older than 2.46, the `github-setup` login SHALL ask gh for a non-expiring token, and the `dev-tooling` guide SHALL name `gh auth login --no-expiring` for a login by hand.

#### Scenario: Login with GitHub CLI 2.108 or later
- **WHEN** `./agent github-setup` starts a device login
- **THEN** gh's `expiring_credentials` setting is `disabled` first, so git prints no token warning and no forwarded helper keeps a token that goes stale

#### Scenario: Older GitHub CLI
- **WHEN** gh does not know the setting
- **THEN** the login goes on as before
