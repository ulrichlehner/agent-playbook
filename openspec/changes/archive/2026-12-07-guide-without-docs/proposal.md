## Why

The user should never have to read the README, a doc, `--help` or release notes, or remember a command. The agent should tell them what to do, when and why, at the moment it matters, without being asked. Parts of this exist (ADR 0027 "simple for the user", the closing block's "Next", "Needs you" reminders, interactive commands), but no core rule says it, and several paths still lean on the user's own reading:

- **Install without an agent:** the installer prints "Needs you" items (trust Codex hooks, re-run for skipped workflow files) once, in the terminal. Nothing records them, so no later session reminds the user.
- **First session after install:** session start says nothing new. The installer's last line asks the user to type a phrase ("where are we?") they must remember.
- **Commands without the why:** the `communicate` skill says what a handed-over command does, not why it matters now. Nothing stops a reply that points to a doc or `--help` instead of giving the step.
- **README:** tells the user to "read the release notes before you update" and lists commands as if the user must learn them.

## What Changes

- **Kit rule 1:** one sentence: the user never needs docs or commands; the agent guides them unasked, at the moment a step matters, with what to do and why. Rule 1 is reworded so the block stays within its 900-token budget.
- **`communicate` skill:** a handed-over step says what, why now and what the user will see. Never send the user to a doc, README, `--help` or release notes: put the step in the reply, a link only as an extra.
- **`reply-check.sh`:** flags a reply that sends the user to read docs ("see the docs", "refer to the README", "check `--help`") instead of giving the step.
- **Installer:** writes each of its "Needs you" items to "Needs you" in `.agents/STATUS.md`, so session start reminds the user until done. Its last line becomes "Start your agent: it guides you from here."
- **Session start, first session:** when the project has never run session start before, it tells the agent to open with up to three lines: what the playbook now does for the user, and their one next step.
- **README:** "Daily use" says you never need these commands, your agent runs them or offers the one you need; the WIP notice says the agent tells you what each update brings.

Out of scope, owned elsewhere: when to ask for `./agent github-setup` (PR 177), failed checks on the default branch.

## Impact

- Capability: `communication` and `installer` (added requirements). Kit: `AGENTS.md` rule 1, `communicate` skill and `reply-check.sh`, `install.sh`, `session-start.sh`. README.
- ADR 0059 "The user never needs the docs" extends ADR 0027.
- Migration 0019, notice only: nothing to change in the project.
- Footprint: about 0 on the block (reworded within budget), about +40 tokens in `communicate`, +30 once on a first session.
- Eval: a task checks that the agent gives a step with its reason instead of a doc link.
