## Why

Weekly self-update check (issue #302, `docs/maintenance.md`). Two sandbox pins that Dependabot cannot see lag behind security releases:

- **Starship 1.28.1** fixes [GHSA-m9f3-8c77-j6v5](https://github.com/starship/starship/security/advisories/GHSA-m9f3-8c77-j6v5): the Erlang and Elixir version probes could run code from a repository. The playbook prompt shows neither, so projects were exposed only with their own prompt config.
- **GitHub CLI 2.108.0** fixes [GHSA-jxhj-jfw3-9f2v](https://github.com/cli/cli/security/advisories/GHSA-jxhj-jfw3-9f2v) and [GHSA-pm92-hqc9-6v6p](https://github.com/cli/cli/security/advisories/GHSA-pm92-hqc9-6v6p) (`gh codespace cp`, `gh extension upgrade`). It also makes new logins expire by default ([announcement](https://github.com/cli/cli/issues/15361)).

Expiring logins do not fit the sandbox yet. One login volume serves every project on the machine. gh before 2.103 cannot renew such a token, so pushes from a project with an older image would fail within hours. The image's git (Debian 12, 2.39) is below the 2.46 that gh recommends, so gh would also print a warning on git calls.

## What Changes

- **Pins:** Starship 1.28.0 to 1.28.1, GitHub CLI 2.107.0 to 2.108.0.
- **Login:** `github-setup` sets `expiring_credentials` to `disabled` before it logs in, and the `dev-tooling` guide names `--no-expiring`. This keeps today's behaviour. A setting instead of a flag, because gh 2.107 in a container that is not rebuilt yet rejects the new flag.
- **Last checked** column in `docs/maintenance.md` updated.

No change needed:

- OpenSpec 2.4.2 rewrites the explore skill text only; Dependabot brings the pin.
- Claude Code reads `AGENTS.md` itself when no `CLAUDE.md` exists. Its docs say an `@AGENTS.md` import can stay, and some sessions still need it.
- opencode V2 deprecates old agent fields; the kit ships no opencode agents.
- Apple container 1.8.0 changes nothing that `./agent` calls.
- Agent Skills, AGENTS.md, Codex docs and claude-code-action v1.0.298: no change.
- create-pull-request 8.1.4 waits for the monthly action bump.

## Impact

- Kit: `.agents/sandbox/Dockerfile`, `github-setup/setup.sh`, `dev-tooling/guide.md`. No step in projects; an existing login stays as it is.
- Footprint: the parts every session loads are unchanged.
