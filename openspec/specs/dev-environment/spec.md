# dev-environment Specification

## Purpose

One dev container holds every dev tool of a project, for agents and editors alike, with a fast shell and shared editor configs (ADR 0035).

These requirements apply where the project adopted the guide (see `guides`, ADR 0047).

## Requirements

### Requirement: All dev tools in the dev container
Every dev tool of a project SHALL be installed in `.devcontainer/Dockerfile`, which builds FROM the published playbook image. `./agent` and the editors SHALL use the same Dockerfile.

#### Scenario: Add a tool
- **WHEN** a project needs a new tool
- **THEN** it is added to `.devcontainer/Dockerfile`, not to the host

#### Scenario: Base image not available
- **WHEN** `./agent` cannot pull the base image
- **THEN** it builds the base image from `.agents/sandbox/Dockerfile` and continues

### Requirement: Same editor configs
VS Code and Zed SHALL have tasks and launch configs with the same names. `editor-check.sh` SHALL fail when the names differ.

#### Scenario: Task only in VS Code
- **WHEN** `.vscode/tasks.json` has a task that `.zed/tasks.json` lacks
- **THEN** `editor-check.sh` names it and exits with an error

### Requirement: Shell with lasting history
The container shell SHALL be zsh with completion and a Starship prompt. Its history SHALL be stored in the project under `.devcontainer/.history/`, which is gitignored.

#### Scenario: Rebuild the container
- **WHEN** the container and its volumes are removed and rebuilt
- **THEN** the shell history is still there
