## Decisions

- **Read the commands from `./agent` at Tab time.** The header comment of `./agent` already lists every command for `./agent help`. Completion parses the same lines, so there is one list. Cost: a `sed` on each Tab, a few milliseconds.
- **Self-contained block in the rc file, not a `source` of a project path.** A path breaks when the project moves or is deleted, and the user has many projects. The block defines one function and registers it for `./agent` and `agent`; zsh matches `./agent` through the command's basename, bash needs both names.
- **zsh without `compinit`:** stock macOS zsh does not load completion. The block loads it only when `compdef` is missing.
- **Ask, don't write silently.** Changing a dotfile on the host is the first thing the playbook leaves outside the project besides the image and the login volume. One question with default yes, remembered per clone in `.git`, and `./agent uninstall` takes it back. ADR 0064 records this.
- **First word only.** Arguments after the command (`openspec ...`, `update --ref`) pass through to other tools; their own completion is out of scope.

## Risks

- A user with a framework (Oh My Zsh, Prezto) already has `compinit`; the guard skips it.
- Fish and other shells: not covered; the question is only asked for zsh and bash.
