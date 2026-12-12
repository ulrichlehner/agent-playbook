## Why

The user asked for shell completion. `./agent` has 14 commands, and today the only way to find them is `./agent help`. The user works in the dev container and keeps the host clean, so Tab should list them there, with no setup.

## What Changes

- **Tab after `./agent` in the dev container shell lists its commands** with their one-line descriptions.
- **One list:** completion reads the commands from the header of `./agent` at Tab time, the same lines `./agent help` prints. A new command needs no second list, and every project gets the commands of its own version.
- **Host untouched:** no rc file, nothing outside the project. Only the first word is completed; arguments belong to the tools behind it.

## Impact

- Specs: `dev-environment` (shell).
- Kit: `.agents/sandbox/zshrc`.
- Footprint: none. No rule or skill text changes.
- Projects: no step. The next image build has it.
