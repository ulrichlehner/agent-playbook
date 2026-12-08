# Distribution: installer, plugin or skills folder

Workpackage 8. A prototype and a comparison, so the owner can decide. No build here.

## Prototype

A throwaway Claude Code plugin was built from `kit/` and passed `claude plugin validate` (Claude Code 2.1.339). It was not merged.

- Skills: `kit/.agents/skills/` copied to `skills/`.
- Hooks: session start, after push and before stop, moved to `hooks/hooks.json`.
- Rules: a plugin cannot ship `AGENTS.md` or `CLAUDE.md`. The prototype prints the rule block from a session-start hook.
- Paths: every `.agents/scripts/` and `.agents/skills/` reference had to change to `${CLAUDE_PLUGIN_ROOT}`.

## Comparison

| | Installer (today) | Claude Code plugin | Plain skills folder |
| :-- | :-- | :-- | :-- |
| Files in the project | 93 | 39 (56 move into the plugin) | 35 (skills only) |
| Harness reach | Claude Code, Codex, opencode | Claude Code only | all three |
| Rule block | `AGENTS.md`, read by every harness | injected by a hook, each session | none |
| Hooks | in the project, same for everyone | in the plugin | none |
| CI checks (PR text, secret scan, review replies) | scripts are in the repo | CI cannot read a plugin, so the scripts stay in the repo | none |
| Update path | update PR in the project, reviewed and merged | each machine updates on its own, no PR | copy by hand |
| Version | one per project, in `playbook.lock` | one per machine, can differ between people | unknown |
| Skill names | `communicate` | `agent-playbook:communicate` | `communicate` |
| Our upkeep | `install.sh`, lock file, update workflow | manifest, marketplace entry, path rewrite | none |

## What it means

- The plugin removes 56 managed files from a project, which is the upkeep the review named.
- It does not remove the rest: `AGENTS.md`, the dev container, the workflows and the scripts CI runs stay in the project. So the installer stays too, or a second mechanism appears next to it.
- It drops Codex and opencode, and it moves the version from the project to each machine. A team could then run different rules on the same repo.
- The plain skills folder loses the rule block, the hooks and the checks. Those are the parts the review found to work.

## Recommendation

Keep the installer as the one way in. Do not ship a plugin now. Look again when the eval baseline shows which parts earn their place: a smaller kit makes the file count a smaller problem by itself.
