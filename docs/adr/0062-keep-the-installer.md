---
status: accepted
date: 2026-12-08
---

# Keep the installer as the one way to distribute the playbook

Follows [ADR 0061](0061-focus-the-playbook.md), which left the distribution form open.

## Context and problem

An outside review asked whether an installer that copies about 90 managed files into each project is the right form. A Claude Code plugin or a plain skills folder would put fewer files in a project. A throwaway plugin was built from `kit/` and validated, then compared with the other two forms in `openspec/changes/focus-the-playbook/distribution.md`.

## Considered options

1. Keep the installer
2. Add a Claude Code plugin for skills and hooks
3. Ship a plain skills folder only

## Decision

Chosen option: "Keep the installer", because the parts that change agent behaviour live in the project and the other forms cannot carry them.

- A plugin cannot ship the rule block, and CI cannot read a plugin. `AGENTS.md`, the workflows and the scripts CI runs would stay in the project, so the installer would stay next to the plugin.
- A plugin reaches Claude Code only, and it moves the version from the project to each machine.
- A plain skills folder loses the rule block, the hooks and the checks.

### Consequences

- Good: one mechanism, one version per project, an update that arrives as a reviewed PR.
- Bad: a project still holds the managed files. The file count falls only when the kit gets smaller.
- Look again after the eval baseline shows which parts earn their place.
