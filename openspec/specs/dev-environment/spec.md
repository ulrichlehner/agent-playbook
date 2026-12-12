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
VS Code and Zed SHALL offer the same commands. A command is a task or a debug/launch config; `editor-check.sh` SHALL compare the set of all commands of each editor and fail when they differ. A trailing parenthetical that holds an address (`localhost`, `127.0.0.1`, a URL or a `:port`) SHALL be ignored in the comparison.

#### Scenario: Task only in VS Code
- **WHEN** `.vscode/tasks.json` has a task that no Zed task or debug config matches
- **THEN** `editor-check.sh` names it and exits with an error

#### Scenario: Launcher in VS Code, task in Zed
- **WHEN** VS Code has a launch config "Dev server" and Zed has a task "Dev server (localhost:4321)"
- **THEN** `editor-check.sh` passes

### Requirement: Shell with lasting history
The container shell SHALL be zsh with completion and a Starship prompt. Its history SHALL be stored in the project under `.devcontainer/.history/`, which is gitignored.

#### Scenario: Rebuild the container
- **WHEN** the container and its volumes are removed and rebuilt
- **THEN** the shell history is still there

### Requirement: Tab completion for ./agent
The container shell SHALL complete the first word after `./agent` with its commands, read from the header of `./agent`, so there is one list. Nothing on the host SHALL change for it.

#### Scenario: Partial command
- **WHEN** the user types `./agent gith` and Tab in the dev container shell
- **THEN** the shell completes `github-setup`

#### Scenario: New command
- **WHEN** a release adds a command to the header of `./agent`
- **THEN** Tab lists it without another change

### Requirement: The playbook repo installs no tools on the host
This repository's own scripts SHALL install tools only inside a container or CI. A script that needs a tool on the host SHALL run itself in the dev container.

#### Scenario: Brand check on the host
- **WHEN** `sh scripts/check.sh` runs on the host
- **THEN** the brand step runs through `./agent`, or is skipped with a note, and nothing is written to the host's cache
