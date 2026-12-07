## ADDED Requirements

### Requirement: Installer steps are reminded
The installer SHALL write each "Needs you" item it prints to "Needs you" in `.agents/STATUS.md`, without duplicates, so session start reminds the user until the item is done. Its last line SHALL tell the user to start their agent, not a phrase to type.

#### Scenario: Codex hooks not trusted yet
- **WHEN** the installer sets up Codex hooks
- **THEN** `.agents/STATUS.md` lists "trust the playbook hooks in Codex" and the next session reminds the user

#### Scenario: Run twice
- **WHEN** the installer runs again with the same open item
- **THEN** `.agents/STATUS.md` lists it once
