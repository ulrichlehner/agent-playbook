# sandbox Specification

## Purpose

All agent tools run in one container image, so nothing is installed on the host (ADR 0016).

## Requirements

### Requirement: No agent tools on the host
All agent tools SHALL run inside the sandbox image. The installer and `./agent` SHALL NOT install Node.js packages on the host.

#### Scenario: Start Claude Code
- **WHEN** the user runs `./agent` in a project with the kit
- **THEN** Claude Code starts inside the sandbox with the project mounted at `/work`

### Requirement: Runtime selection
`./agent` SHALL use Apple `container` on macOS when it is installed, else Docker, else Podman. `AGENT_RUNTIME` SHALL override the choice.

#### Scenario: Fresh Mac
- **WHEN** no runtime is installed on an Apple silicon Mac
- **THEN** `./agent` offers to install Apple `container` after one confirmation
- **AND** if the user declines, it names Codespaces as the no-install option

### Requirement: Minimal mounts
The sandbox SHALL mount only the project folder and one named volume for tool logins.

#### Scenario: Host files stay private
- **WHEN** a tool in the sandbox lists the home folder
- **THEN** it sees only the `agent-home` volume, not the host home folder

### Requirement: Pinned versions
The sandbox image SHALL pin every tool version where Dependabot can update it (`package.json`, image tags and digests), and the image tag SHALL change when the sandbox files change.

#### Scenario: Version bump
- **WHEN** Dependabot changes a version in the sandbox files
- **THEN** the next `./agent` run builds a new image once
