## ADDED Requirements

### Requirement: Hooks merge into existing settings
The installer SHALL add each kit hook (session start, after push) to an existing `.claude/settings.json` that lacks it, keeping the project's own hooks and settings.

#### Scenario: Project with its own settings
- **WHEN** a project's `.claude/settings.json` has its own hooks and no after-push hook
- **THEN** the update adds the after-push `PostToolUse` entry and keeps every existing entry

#### Scenario: Already merged
- **WHEN** the after-push hook is already present
- **THEN** the update leaves the file unchanged
