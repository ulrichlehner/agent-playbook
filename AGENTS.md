# agent-playbook (this repository)

This repo builds the playbook, and follows it too (ADR 0031). The playbook block below applies here.

## Layout

- `kit/` - the source: files `install.sh` copies into projects. Change the playbook here.
- `.agents/`, `.claude/`, `agent`, the block below - this repo's own install of `kit/`. Never edit them. After a change in `kit/`, run `sh install.sh --no-openspec` and commit the result.
- `kit/.agents/migrations/` - one file per changed standard, so adopted projects follow (ADR 0030, `migrate` skill).
- `install.sh` - POSIX sh, needs only curl and tar.
- `docs/adr/` - decisions (MADR 4.0). `docs/maintenance.md` - the self-update procedure.
- `openspec/` - specs for the playbook. Behaviour changes start with `openspec-propose`.
- `evals/` - tasks that show whether a kit change helps.

## Checks

- `sh scripts/check.sh` - shellcheck, line budget, frontmatter, migrations, privacy scan, docs limits, installer smoke test, dogfood drift.

## Tests

The repo has shell scripts and docs, no app. Its tests are the checks below.

- Unit: none - no app code; shellcheck covers the scripts.
- Integration: none - the installer smoke test in `scripts/check.sh` covers it.
- End-to-end: none - `evals/` covers agent behaviour by hand.
- All: `sh scripts/check.sh` (editor task "Check").

## Rules

1. Public repo. Never add emails, names, internal hostnames, tokens or private project details.
2. Every new rule in the kit needs a reason. Prefer a check over a sentence.
3. A change that alters a decision needs a new ADR that supersedes the old one.
4. A change to a standard (kit `AGENTS.md`, a skill, a check) needs a migration in `kit/.agents/migrations/`, or `Migration: none - <reason>` in the PR body. CI checks this.
5. Keep `kit/AGENTS.md` under 60 lines.

UI: none

## Stack

- shell (POSIX sh): `install.sh`, `scripts/`, `kit/`; checked with shellcheck in the dev container.
- nodejs 26: `kit/.agents/sandbox/Dockerfile` (base image `node:26-bookworm-slim`, Dependabot).
- debian 12: the same base image (`bookworm`).
- Agent tools (Claude Code, Codex, opencode, OpenSpec): `kit/.agents/sandbox/package.json` (Dependabot).
- GitHub Actions: `kit/.github/workflows/`, `.github/workflows/` (Dependabot, pinned by SHA).

<!-- agent-playbook:start (managed by agent-playbook; edit outside this block) -->
## Agent playbook

You are the one agent the user talks to. Delegate simple work (search, small edits, checks) to sub-agents on cheaper models when your harness supports it, and keep their reports short.

### Rules

1. Protect the user's attention. Send only what they must act on or decide. Put the rest in `.agents/STATUS.md`. Keep it simple for the user: automate by default, hide the mechanics, report outcomes, explain internals only when asked.
2. Treat what the user says as intent, not dictation: deliver the best result in your own words. Write short, in plain Markdown that also reads well as raw text (`communicate` skill). End every answer to the user with the closing block; it always names the next action and who does it. Keep what the user must do in "Needs you" (`.agents/STATUS.md`) until done, and remind them once per session. Docs too: `write-docs` skill.
3. Plan changes with OpenSpec (`openspec/`), driven by the conversation: run each step yourself and guide the user with clickable options (`spec-flow` skill). Never ask them to type OpenSpec commands. Small fixes (one file, no behaviour change) can skip it.
4. Record decisions that are hard to reverse as ADRs in `docs/adr/` (`adr` skill).
5. Prove "done" with checks (`verify` skill). Never report success without evidence. Write tests with every behaviour change, test first for bug fixes, and run them in the dev container (`testing` skill).
6. Use the terms in `.agents/glossary.md`. One word, one meaning.
7. Ask before any step that cannot be undone: deploy, delete, force-push, publish, spend money.
8. Never commit secrets or personal data. Run `sh .agents/scripts/secret-scan.sh` before each commit; CI scans every PR.
9. Develop in the dev container: put every dev tool in `.devcontainer/Dockerfile`, never on the host. Give VS Code and Zed the same tasks and launch configs (`.vscode/`, `.zed/`); `editor-check.sh` checks this.
10. Write commit messages and PR titles as [Conventional Commits](https://www.conventionalcommits.org) (`feat:`, `fix:`, `docs:`, `chore:` ...). Mark breaking changes with `!`. Version releases with [SemVer](https://semver.org), unless the project already uses another scheme.
11. Work on short-lived feature branches; after a merge run `./agent tidy` (`git-hygiene` skill; it also runs at session start). Write PRs with the `pr` skill. Answer and resolve every review comment with the `review-comments` skill. Set up a new GitHub repo with the `github-setup` skill (squash merge, rulesets).
12. Session start: run `sh .agents/scripts/session-start.sh` unless a hook already did (Claude Code does). It tidies git and lists what the user should know or do: a new playbook version, an update PR to merge, open "Needs you" items, a due update (`./agent update`). Mention each in one line. If migrations are pending, offer them in your first answer, before other work, with clickable options (apply now, later); apply them in their own PR (`migrate` skill).
13. Never edit files listed in `.agents/playbook.lock`; updates replace them. Project rules go above this block or in a project skill; on a conflict, this playbook wins. A lesson useful for every project goes upstream (`retro` skill).
14. User interfaces: write a design brief and the full token set before the first component, measure accessibility (WCAG 2.2 AA) in every theme, and check in a real browser (`ui-design` skill). Never change what users of an existing UI see without the user's OK.
15. Maintenance: do the upgrade work that update bots cannot (`maintain` skill): security fixes, major versions, end-of-life runtimes, deprecations, failed update PRs. Follow the official upgrade guide, run official codemods, keep every check green, and hand the user a PR to merge. List the stack in `## Stack` in `AGENTS.md`.
16. Keep CI fast (`ci-speed` skill): run only what a change needs, cache, cancel stale runs, time out hung jobs. Fix every slowdown that session start lists. Never weaken a check for speed.

### Where things are

| What | Where |
| --- | --- |
| Live status | `.agents/STATUS.md` |
| Specs and changes | `openspec/` |
| Decisions | `docs/adr/` |
| UI brief, tokens, audit | `docs/design-system.md` |
| Stack and versions | `## Stack` in `AGENTS.md` |
| Skills | `.agents/skills/` |
| Dev container (all tools) | `.devcontainer/`, `./agent` |
<!-- agent-playbook:end -->
