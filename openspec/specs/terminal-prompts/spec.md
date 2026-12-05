# terminal-prompts Specification

## Purpose

Terminal steps guide the user; agents run every command they can (ADR 0048).

## Requirements

### Requirement: Interactive commands in a terminal
Every playbook command that the user runs SHALL ask for what it needs in the terminal, show what it will change, and change nothing before the user confirms.

#### Scenario: GitHub setup without options
- **WHEN** the user runs `./agent github-setup` in a terminal
- **THEN** it shows the settings and a menu to save them to GitHub, edit the required checks or approvals first, or cancel

#### Scenario: Command menu
- **WHEN** the user runs `./agent help` in a terminal
- **THEN** it shows a menu of the commands and runs the chosen one

### Requirement: Options state their outcome
Every option in a prompt SHALL say what happens when it is chosen, including whether anything is saved. A bare verb such as "Apply" SHALL NOT be an option.

#### Scenario: Save or edit first
- **WHEN** `./agent github-setup` asks to save the settings
- **THEN** the options read "Save: write all settings above to GitHub now" and "Edit ... first (nothing saved yet)"

### Requirement: No waiting without a terminal
Prompts SHALL read the terminal only. Without one, they SHALL take their default, and `AGENT_YES=1` or `--yes` SHALL answer yes.

#### Scenario: Agent or CI runs a command
- **WHEN** an agent runs `./agent update` with no terminal
- **THEN** it updates without a prompt

### Requirement: Agents run commands themselves
Agents SHALL run commands themselves when they can. When the user must run one, the agent SHALL give one command that asks for what it needs, not a list of flags.

#### Scenario: Login needed
- **WHEN** a step needs the user's GitHub login
- **THEN** the agent gives `./agent github-setup` as one command and says what the user will see
