## MODIFIED Requirements

### Requirement: Managed files are replaced
The installer SHALL replace every file listed in `.agents/playbook.lock` with the playbook version. Project-owned files (outside the lock) SHALL NOT be changed, except the playbook block in `AGENTS.md` and the `.DS_Store` line in `.gitignore`.

#### Scenario: User edited a managed file
- **WHEN** a managed file differs from the checksum in `.agents/playbook.lock`
- **THEN** the installer replaces it with the playbook version
- **AND** the report lists the file and says where project rules belong

#### Scenario: Existing AGENTS.md
- **WHEN** `AGENTS.md` exists without the playbook block
- **THEN** the installer appends the block and keeps all other content

## ADDED Requirements

### Requirement: macOS Finder files are ignored
The installer SHALL make sure the project ignores `.DS_Store` files, without counting the user's global git excludes.

#### Scenario: Project without the rule
- **WHEN** the project's ignore rules do not cover `.DS_Store` and `.gitignore` has no `.DS_Store` line
- **THEN** the installer appends `.DS_Store` to `.gitignore`, creating it if missing
- **AND** the report lists `.gitignore`

#### Scenario: Project already ignores it
- **WHEN** `.gitignore` already has a line that covers or negates `.DS_Store`
- **THEN** the installer does not change `.gitignore`
