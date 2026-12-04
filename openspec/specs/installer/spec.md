# installer Specification

## Purpose

`install.sh` applies the playbook to a new or existing project with one command and no configuration.

## Requirements

### Requirement: Zero-config install
The installer SHALL run with no arguments and no dependencies besides a POSIX shell, curl and tar.

#### Scenario: Fresh project
- **WHEN** a user runs the install command in an empty git repository
- **THEN** `AGENTS.md`, `.agents/` and `docs/adr/0000-template.md` exist
- **AND** harness files exist for every detected harness, or for all three if none is detected

### Requirement: Never overwrite user changes
The installer SHALL NOT overwrite a file that the user changed after the last install.

#### Scenario: User edited a managed file
- **WHEN** a managed file differs from the checksum in `.agents/playbook.lock`
- **THEN** the installer keeps the file and writes the new version to `<file>.playbook-new`
- **AND** the report lists the file under "Needs you"

#### Scenario: Existing AGENTS.md
- **WHEN** `AGENTS.md` exists without the playbook block
- **THEN** the installer appends the block and keeps all other content

### Requirement: Idempotent update
Running the installer again SHALL be the update path, and a second run with no upstream change SHALL change no files.

#### Scenario: Second run
- **WHEN** the installer runs twice with the same kit version
- **THEN** `git status` shows no changes after the second run

### Requirement: Harness adapters from one source
The installer SHALL generate harness agent files from `.agents/roles/` and `.agents/models.yaml`.

#### Scenario: Claude Code and opencode
- **WHEN** Claude Code and opencode are set up
- **THEN** `.claude/agents/<role>.md` and `.opencode/agents/<role>.md` exist for each role, with the model of the role's tier
- **AND** each skill in `.agents/skills/` is linked into `.claude/skills/`
