## ADDED Requirements

### Requirement: Tab completion for ./agent
Tab after `./agent` SHALL list its commands in zsh and bash, in the dev container without setup and on the host after one question. The commands SHALL come from the header of `./agent`, so there is one list. On the host, `./agent` SHALL ask at most once per clone, only in a terminal, before it adds a marked block to the user's shell rc file, and `./agent uninstall` SHALL remove that block.

#### Scenario: Dev container
- **WHEN** the user types `./agent gi` and Tab in the dev container shell
- **THEN** the shell completes `github-setup` and offers `guides`

#### Scenario: First run on a Mac
- **WHEN** the user runs `./agent` in a terminal for the first time in a clone and the shell is zsh
- **THEN** `./agent` asks once whether to turn on Tab completion, default yes
- **AND** on yes, `~/.zshrc` gets one marked block, and a second yes adds no second block

#### Scenario: No terminal
- **WHEN** an agent or CI runs `./agent`
- **THEN** nothing is asked and no rc file changes

#### Scenario: Uninstall
- **WHEN** the user runs `./agent uninstall`
- **THEN** the marked block leaves the rc file and nothing else in it changes
