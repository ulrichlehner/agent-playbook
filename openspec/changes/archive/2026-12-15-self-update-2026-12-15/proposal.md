## Why

Weekly self-update check (issue #270, `docs/maintenance.md`). Codex 0.176 changed how it lists skills: by default it shows only their names and picks a skill only when its name matches the task ([Codex skills docs](https://learn.chatgpt.com/docs/build-skills.md), feature `omit_skill_descriptions` in `codex-rs/features/src/lib.rs`, on by default in 0.177.1). Every playbook skill says when to use it in its description, and the sandbox already ships Codex 0.177.1, so in Codex most skills stop triggering on their own. The GitHub CLI pin also lags one release.

## What Changes

- **Codex config:** the kit adds `.codex/config.toml` with `[features] omit_skill_descriptions = false`. Codex reads project config in trusted projects, and `features` is allowed there (`sanitize_project_config` in `codex-rs/config/src/loader/mod.rs`). The project owns the file: the installer adds it once, adds the key to an existing file that lacks it, and keeps a project's own value.
- **GitHub CLI** 2.106.1 to 2.107.0 in the sandbox image. Routine release; no change to `gh api`, which the kit uses.
- **Last checked** column in `docs/maintenance.md` updated.

No change needed: OpenSpec 2.4.0 and 2.4.1 (presets, dedicated store checkouts, `init`/`update` ask before they discard global skill edits; `openspec update .` in a project with its own skills runs without asking, tried with 2.4.1), Agent Skills spec, AGENTS.md, Claude Code and opencode docs, claude-code-action v1.0.298 (still v1, used only in this repo's workflow), Starship 1.28.0 and Apple container 1.7.1 (current). peter-evans/create-pull-request 8.1.4 waits for the monthly action bump: it has no security fix.

## Impact

- Kit: `.codex/config.toml` (new, project-owned), `install.sh`, `.agents/sandbox/Dockerfile`. Projects with Codex get the setting with the next update; no manual step.
- Footprint: unchanged for the measured parts. In Codex the skill list again carries the descriptions, as the budget already counts them.
