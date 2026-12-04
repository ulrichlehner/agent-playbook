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

### Requirement: Managed files are replaced
The installer SHALL replace every file listed in `.agents/playbook.lock` with the playbook version. Project-owned files (outside the lock) SHALL NOT be changed, except the playbook block in `AGENTS.md`.

#### Scenario: User edited a managed file
- **WHEN** a managed file differs from the checksum in `.agents/playbook.lock`
- **THEN** the installer replaces it with the playbook version
- **AND** the report lists the file and says where project rules belong

#### Scenario: Existing AGENTS.md
- **WHEN** `AGENTS.md` exists without the playbook block
- **THEN** the installer appends the block and keeps all other content

### Requirement: Idempotent update
Running the installer again SHALL be the update path, and a second run with no upstream change SHALL change no files.

#### Scenario: Second run
- **WHEN** the installer runs twice with the same kit version
- **THEN** `git status` shows no changes after the second run

### Requirement: Skills for every harness
The installer SHALL link each skill in `.agents/skills/` into `.claude/skills/` when Claude Code is set up.

#### Scenario: Claude Code
- **WHEN** Claude Code is set up
- **THEN** `.claude/skills/<skill>` links to `.agents/skills/<skill>` for each skill

### Requirement: Removed playbook files are removed
The installer SHALL delete each file listed in the old `.agents/playbook.lock` that the kit no longer has, and each dangling link in `.claude/skills/`.

#### Scenario: A skill leaves the playbook
- **WHEN** the lock lists `.agents/skills/old/SKILL.md` and the kit has no such file
- **THEN** the installer deletes it and its `.claude/skills/old` link
- **AND** the report lists both under "Removed"

### Requirement: Migrations follow changed standards
The installer SHALL keep the `migrated` line in `.agents/playbook.lock` on update, and a new install SHALL start with no migration applied.

#### Scenario: New install
- **WHEN** the installer runs in a project without `.agents/playbook.lock`
- **THEN** `migrate.sh` lists every file in `.agents/migrations/` as pending
- **AND** the report says how many migrations are pending

#### Scenario: Update after a migration
- **WHEN** the lock has `migrated 0001` and the installer runs again
- **THEN** the lock still has `migrated 0001`
- **AND** `migrate.sh` lists only migrations after 0001

### Requirement: The playbook repo installs its own kit
Installing `kit/` into the playbook repo SHALL change no files.

#### Scenario: Drift
- **WHEN** a PR changes `kit/` but not the installed copy
- **THEN** `scripts/check.sh` fails and names the files
