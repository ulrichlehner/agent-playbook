## MODIFIED Requirements

### Requirement: Installer steps are reminded
The installer SHALL write to "Needs you" in `.agents/STATUS.md` only steps that the user must take and that no session-start check finds, without duplicates. It SHALL NOT write a step that the agent does itself, and it SHALL write a harness step only where that harness is in use on the machine. Its last line SHALL tell the user to start their agent, not a phrase to type.

#### Scenario: Codex hooks not trusted yet
- **WHEN** the installer sets up Codex hooks and the `codex` command is on the path
- **THEN** `.agents/STATUS.md` lists "trust the playbook hooks in Codex" and the next session reminds the user

#### Scenario: Update by the workflow
- **WHEN** the `playbook-update` workflow runs the installer with `--skip-workflows`
- **THEN** `.agents/STATUS.md` gains no line, because the agent finishes the update PR

#### Scenario: Run twice
- **WHEN** the installer runs again with the same open item
- **THEN** `.agents/STATUS.md` lists it once

## ADDED Requirements

### Requirement: State that a fresh clone needs is in the lock
What a later session must know SHALL be a state line in `.agents/playbook.lock`, never a file in `.git`: the version the user heard of (`news`), and the version a project came from while steps of `.agents/UPDATING.md` are open (`steps`). The installer SHALL keep these lines on an update. Files in `.git` SHALL hold caches only.

#### Scenario: Update with open steps
- **WHEN** the installer moves a project to a version whose `UPDATING.md` has steps for versions after the old one
- **THEN** the lock gets `steps <old version>`
- **AND** session start asks for the steps in every clone until `playbook-version.sh --steps-done` removes the line

#### Scenario: Fresh clone
- **WHEN** session start runs in a new clone of an adopted project
- **THEN** it prints no greeting and repeats no offer that the lock records as said

