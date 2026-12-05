---
status: accepted
date: 2026-12-05
---

# Commands the user runs are interactive; agents run the rest

## Context and problem

Some steps need the user at a terminal: a GitHub login, a password, a choice only they can make. The playbook's commands mixed prompts and flags. A user had to remember options such as `--yes` or `--checks`, and an agent sometimes handed over a list of flags to fill in. The user wants a terminal step to guide them instead.

## Considered options

1. One small prompt helper in POSIX sh (`.agents/scripts/ask.sh`), used by every playbook command
2. A prompt tool such as gum or fzf
3. Keep flags, and document them better

## Decision

Chosen option 1.

- **Agents run commands themselves** where they can. When the user must run one, the agent gives one command that asks for what it needs (`communicate` skill, `AGENTS.md` rule 7).
- **Every playbook command is interactive in a terminal:** it shows what it will do, asks with a menu (arrow keys or a number) or a yes/no question with a clear default, and changes nothing before the user confirms. `./agent help` is a menu of the commands.
- **Without a terminal nothing waits.** Prompts read `/dev/tty`; when there is none (CI, agents), they take their default. `AGENT_YES=1` and `--yes` answer yes. Flags stay for scripts and CI.
- **One helper, checked.** `ask.sh` has `ask_yes`, `ask_pick` and `ask_text`. `scripts/check.sh` fails when a kit script reads the terminal without it.
- Option 2 adds a binary to the host and the image; `./agent` runs on the host before any container exists. Option 3 keeps the friction.

### Consequences

- Good: the user needs one command and no options. CI and agents keep working unchanged.
- Good: a new script gets the same prompts with three functions.
- Bad: the arrow-key menu uses `stty` and ANSI codes. A terminal without them (`TERM=dumb`) gets a numbered list.
