## Why

Weekly self-update check (issue #302, `docs/maintenance.md`). Two sandbox tools have security releases. GitHub CLI 2.108.0 fixes `gh codespace cp` and `gh extension upgrade`. Starship 1.28.1 fixes GHSA-m9f3-8c77-j6v5 and GHSA-2jjw-h2m9-gg6v.

GitHub CLI 2.108.0 also makes `gh auth login` ask for an expiring token by default. Git before 2.46 cannot mark such a token as non-cacheable, and the sandbox has Debian 12's git 2.39. Tried with gh 2.108.0, git 2.43 and the sandbox's git settings: `git credential fill` prints a warning, and the helper an editor forwards stores the token. That copy goes stale within hours.

## What Changes

- **GitHub CLI** 2.107.0 to 2.108.0 and **Starship** 1.28.0 to 1.28.1 in the sandbox image.
- **GitHub login:** `github-setup` sets gh's `expiring_credentials` to `disabled` before the device login. The `dev-tooling` guide says `gh auth login --no-expiring`. Logins behave as before; existing ones are untouched. Drop this when the sandbox has git 2.46 or newer.
- **Last checked** column in `docs/maintenance.md` updated.

No change needed:

- OpenSpec 2.4.2 shortens the explore skill and moves parts into `references/`. `openspec update .` with 2.4.2 ran without asking in a copy of this repo. Dependabot bumps the pin.
- Codex 0.179.0 still has `omit_skill_descriptions` on by default, so the kit's setting stays.
- Apple container 1.8.0: security fixes, and ordered journaling for new volumes. Its commit list shows nothing that breaks a command `./agent` runs.
- Agent Skills spec, AGENTS.md, Claude Code and opencode docs: they match what the kit does.
- claude-code-action v1.0.298 is current. peter-evans/create-pull-request 8.1.4 waits for the monthly action bump.

## Impact

- Kit: `.agents/sandbox/Dockerfile`, `github-setup/setup.sh`, `dev-tooling/guide.md`. No manual step in projects.
- Footprint: unchanged for what loads every session.
