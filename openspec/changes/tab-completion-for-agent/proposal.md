## Why

The user asked for shell completion. `./agent` has 14 commands, and today the only way to find them is `./agent help`. Tab should show them, on the host (zsh on macOS, bash on Linux) and in the dev container, with no setup step to remember.

## What Changes

- **One completion file:** `.agents/scripts/completion.sh` completes the first word after `./agent` in zsh and bash. It reads the command list from the header of `./agent` in the current folder at Tab time, so a new command needs no second list and every project gets its own version's commands.
- **Dev container:** the shell loads it. Nothing to do.
- **Host:** the first `./agent` run in a terminal asks once per clone: "Turn on Tab completion for ./agent? Adds a marked block to ~/.zshrc." Default yes. The block is self-contained (no path into a project), so one block serves every project. Without a terminal nothing is asked.
- **`./agent completion`** turns it on later, for anyone who said no.
- **`./agent uninstall`** removes the block, so the promise "nothing left outside the project" holds.

## Impact

- Specs: `sandbox` (host shell file is the one thing outside the project, with consent).
- Kit: `agent`, new `.agents/scripts/completion.sh`, `.agents/sandbox/zshrc`.
- Footprint: none. No rule or skill text changes.
- Projects: no step. The next `./agent` run in a terminal asks once.
