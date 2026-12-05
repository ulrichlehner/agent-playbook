## Why

When the user must run something in a terminal, the playbook made them remember flags, and agents sometimes handed over flag lists. Terminal steps should guide the user (ADR 0048).

## What Changes

- New `.agents/scripts/ask.sh`: yes/no, arrow-key menu and text prompts on `/dev/tty`; defaults without a terminal; `AGENT_YES=1` answers yes.
- `./agent github-setup`: asks for the repo when it cannot detect it; after the plan, a menu to apply, change checks or approvals, or cancel.
- `./agent guides`, `./agent update`, `./agent uninstall`, the runtime install offer and the installer use the helper. `./agent update` confirms the version change first. New `./agent help` menu.
- Core rule 7 and the `communicate` skill: agents run commands themselves; the user gets one interactive command, never a list of flags.

## Impact

- Capabilities: new `terminal-prompts`. Kit: `AGENTS.md` rule 7, `communicate` and `github-setup` skills, `agent`, `guides.sh`, `setup.sh`, installer.
- Migration: none - no project content changes; the new behaviour arrives with the update.
