## MODIFIED Requirements

### Requirement: Same editor configs
VS Code and Zed SHALL offer the same commands. A command is a task or a debug/launch config; `editor-check.sh` SHALL compare the set of all commands of each editor and fail when they differ. A trailing parenthetical that holds an address (`localhost`, `127.0.0.1`, a URL or a `:port`) SHALL be ignored in the comparison.

#### Scenario: Task only in VS Code
- **WHEN** `.vscode/tasks.json` has a task that no Zed task or debug config matches
- **THEN** `editor-check.sh` names it and exits with an error

#### Scenario: Launcher in VS Code, task in Zed
- **WHEN** VS Code has a launch config "Dev server" and Zed has a task "Dev server (localhost:4321)"
- **THEN** `editor-check.sh` passes
