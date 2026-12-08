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
The installer SHALL replace every file listed in `.agents/playbook.lock` with the playbook version. Project-owned files (outside the lock) SHALL NOT be changed, except the playbook block in `AGENTS.md` and the `.DS_Store` line in `.gitignore`.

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

### Requirement: Codex gets the kit hooks
When Codex is a harness, the installer SHALL add `.codex/hooks.json` with the session-start and after-push hooks, or merge the missing ones into an existing file, keeping the project's own hooks.

#### Scenario: New Codex project
- **WHEN** a project installs with the codex harness and has no `.codex/hooks.json`
- **THEN** the installer adds it with both hooks and says that Codex asks once to trust them

#### Scenario: Existing Codex hooks
- **WHEN** `.codex/hooks.json` has the project's own hooks and no after-push hook
- **THEN** the update adds the after-push entry and keeps every existing entry

#### Scenario: Codex payload
- **WHEN** Codex runs `after-push.sh` after a successful `git push`, with no `CLAUDE_PROJECT_DIR`
- **THEN** the script finds the branch from the payload's `cwd` and returns the reminder as `additionalContext`

### Requirement: Hooks merge into existing settings
The installer SHALL add each kit hook (session start, after push) to an existing `.claude/settings.json` that lacks it, keeping the project's own hooks and settings.

#### Scenario: Project with its own settings
- **WHEN** a project's `.claude/settings.json` has its own hooks and no after-push hook
- **THEN** the update adds the after-push `PostToolUse` entry and keeps every existing entry

#### Scenario: Already merged
- **WHEN** the after-push hook is already present
- **THEN** the update leaves the file unchanged

### Requirement: OpenSpec skills follow the sandbox
On an update the installer SHALL run `openspec update` in the sandbox for a project that has `openspec/` and OpenSpec-generated skills, and SHALL run `openspec init` only on a first install. `--no-openspec` SHALL skip both.

#### Scenario: OpenSpec upgrade
- **WHEN** `./agent update` installs a release whose sandbox has a newer OpenSpec
- **THEN** the OpenSpec skills are regenerated by that version and the report lists them as updated

#### Scenario: Project without OpenSpec
- **WHEN** the installer updates a project that has no `openspec/`
- **THEN** it does not create `openspec/`

#### Scenario: Update PR from CI
- **WHEN** the update workflow moves the sandbox's OpenSpec version
- **THEN** the PR body has an `OpenSpec:` line, and session start tells the agent to finish the PR with `./agent update`

### Requirement: Installer steps are reminded
The installer SHALL write each "Needs you" item it prints to "Needs you" in `.agents/STATUS.md`, without duplicates, so session start reminds the user until the item is done. Its last line SHALL tell the user to start their agent, not a phrase to type.

#### Scenario: Codex hooks not trusted yet
- **WHEN** the installer sets up Codex hooks
- **THEN** `.agents/STATUS.md` lists "trust the playbook hooks in Codex" and the next session reminds the user

#### Scenario: Run twice
- **WHEN** the installer runs again with the same open item
- **THEN** `.agents/STATUS.md` lists it once

### Requirement: macOS Finder files are ignored
The installer SHALL make sure the project ignores `.DS_Store` files, without counting the user's global git excludes.

#### Scenario: Project without the rule
- **WHEN** the project's ignore rules do not cover `.DS_Store` and `.gitignore` has no `.DS_Store` line
- **THEN** the installer appends `.DS_Store` to `.gitignore`, creating it if missing
- **AND** the report lists `.gitignore`

#### Scenario: Project already ignores it
- **WHEN** `.gitignore` already has a line that covers or negates `.DS_Store`
- **THEN** the installer does not change `.gitignore`
