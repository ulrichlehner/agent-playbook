## Why

Weekly self-update check (issue #196, `docs/maintenance.md`). Three pins in the kit lag their upstream releases. Dependabot does not watch `kit/.github/workflows/` or the Starship `ARG`, so this check is their only update path.

## What Changes

- **Starship** 1.27.0 to 1.28.0 in the sandbox image. It strips terminal control characters from untrusted prompt text ([release notes](https://github.com/starship/starship/releases/tag/v1.28.0)).
- **actions/checkout** v5.1.0 to v7.0.1 in the kit workflows, as `pr-dependencies` already uses. v6 keeps credentials in a separate file and v7 blocks fork checkouts for `pull_request_target` and `workflow_run`, which no kit workflow uses ([changelog](https://github.com/actions/checkout/blob/main/CHANGELOG.md)).
- **dependabot/fetch-metadata** v2.5.0 to v3.1.0 in `dependabot-automerge`. Same inputs and outputs; it runs on Node.js 24.
- **Last checked** column in `docs/maintenance.md` updated.

No change needed: OpenSpec (2.3.0 is current), Agent Skills spec, AGENTS.md, Claude Code, Codex and opencode docs, claude-code-action (v1.0.296, still v1), GitHub CLI (2.106.1 is current), Apple container 1.7.1 (`system start --enable-kernel-install` and `system status` still work as `./agent` uses them).

## Impact

- Kit: `.agents/sandbox/Dockerfile`, `.github/workflows/*.yml`. Projects get them with the next update.
- No migration: managed files, replaced by the update.
- Footprint: unchanged.
