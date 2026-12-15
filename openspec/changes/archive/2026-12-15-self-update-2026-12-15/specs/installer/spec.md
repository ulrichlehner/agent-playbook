## ADDED Requirements

### Requirement: Codex shows skill descriptions
When Codex is a harness, the installer SHALL make sure `.codex/config.toml` sets `omit_skill_descriptions = false` under `[features]`, so Codex lists each skill with its description. It SHALL keep the project's own keys and a value the project set itself.

#### Scenario: New Codex project
- **WHEN** a project installs with the codex harness and has no `.codex/config.toml`
- **THEN** the installer adds the kit's file with the setting

#### Scenario: Existing config without the setting
- **WHEN** `.codex/config.toml` exists, with or without a `[features]` table, and does not set `omit_skill_descriptions`
- **THEN** the installer adds the setting once, under the one `[features]` table, and keeps every other line

#### Scenario: The project chose otherwise
- **WHEN** `.codex/config.toml` already sets `omit_skill_descriptions`
- **THEN** the installer leaves the file as it is
