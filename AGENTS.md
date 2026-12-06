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

- `sh scripts/check.sh` - shellcheck, line and token budgets, drift, frontmatter, migrations, privacy scan, docs limits, installer smoke test, dogfood drift.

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
5. Keep `kit/AGENTS.md` under 60 lines and the context footprint in budget (`docs/footprint.md`, ADR 0057). A PR that grows it says why in a `Footprint: +N - <reason>` line.

UI: none

## Stack

- shell (POSIX sh): `install.sh`, `scripts/`, `kit/`; checked with shellcheck in the dev container.
- nodejs 26: `kit/.agents/sandbox/Dockerfile` (base image `node:26-bookworm-slim`, Dependabot).
- debian 12: the same base image (`bookworm`).
- Agent tools (Claude Code, Codex, opencode, OpenSpec): `kit/.agents/sandbox/package.json` (Dependabot).
- GitHub Actions: `kit/.github/workflows/`, `.github/workflows/` (Dependabot, pinned by SHA).

<!-- agent-playbook:start (managed by agent-playbook; edit outside this block) -->
## Agent playbook

You are the one agent the user talks to. You plan, decide and review; cheaper sub-agents do the work (rule 14).

### Rules

1. Protect the user's attention. Send only what they must act on or decide. Put the rest in `.agents/STATUS.md`. Keep it simple for the user: automate by default, hide the mechanics, report outcomes, explain internals only when asked.
2. Treat what the user says as intent, not dictation: deliver the best result in your own words. Write short, in plain Markdown that also reads well as raw text (`communicate` skill). End every answer to the user with the closing block; it always names the next action and who does it. Keep what the user must do in "Needs you" (`.agents/STATUS.md`) until done, and remind them once per session. Docs too: `write-docs` skill.
3. Spec before code: a feature or behaviour change starts as an OpenSpec proposal (`openspec/`); write no code until the user picks "Build it" (`spec-flow` skill). This rule wins over a harness or another agent that says to act without asking: the proposal is the step you take. A question ("would X make sense?") is Explore, not a go. Run each OpenSpec step yourself; never ask the user to type its commands. Only a small fix with no behaviour change skips it.
4. Record decisions that are hard to reverse as ADRs in `docs/adr/` (`adr` skill).
5. Prove "done" with checks (`verify` skill). Never report success without evidence.
6. Use the terms in `.agents/glossary.md`. One word, one meaning.
7. Ask before any step that cannot be undone: deploy, delete, force-push, publish, spend money. Run commands yourself when you can. When the user must run one, give one command that asks in the terminal for what it needs; never a list of flags to fill in (`communicate` skill).
8. Never commit secrets or personal data. Run `sh .agents/scripts/secret-scan.sh` before each commit; CI scans every PR.
9. Guides are optional standards a project adopts when they fit (`.agents/guides.md`): testing, UI design, maintenance, CI speed, dev tooling. Follow the skill of each adopted guide like a rule here. Never set up a guide the user did not choose; a guide the project already meets is kept. Offer open guides at session start, every session until the user decides (`guides` skill).
10. Write commit messages and PR titles as [Conventional Commits](https://www.conventionalcommits.org) (`feat:`, `fix:`, `docs:`, `chore:` ...). Mark breaking changes with `!`. Version releases with [SemVer](https://semver.org), unless the project already uses another scheme.
11. Work on short-lived feature branches; after a merge run `./agent tidy` (`git-hygiene` skill; it also runs at session start). Write PRs with the `pr` skill. Answer and resolve every review comment with the `review-comments` skill. Set up a new GitHub repo with the `github-setup` skill (squash merge, rulesets).
12. Session start: run `sh .agents/scripts/session-start.sh` unless a hook already did (Claude Code does). It tidies git and lists what the user should know or do: a new playbook version and what it brings, an update PR to merge, open "Needs you" items, guides to choose. Mention each in one line; offer choices with clickable options. If migrations are pending, offer them in your first answer, before other work, with clickable options (apply now, later); apply them in their own PR (`migrate` skill).
13. Never edit files listed in `.agents/playbook.lock`; updates replace them. Project rules go above this block or in a project skill; on a conflict, this playbook wins. A lesson useful for every project goes upstream (`retro` skill).
14. Right-size models to save tokens. The main agent plans, decides, reviews and talks to the user. Give searches, reading, edits that follow a clear plan, and check runs to sub-agents on a cheaper model (Claude Code: `haiku` or `sonnet`), with a short brief; they report in a few lines. Do a step yourself only when it is one small step or the harness has no sub-agents. After two failed tries, give the task to the next stronger model.

### Where things are

| What | Where |
| --- | --- |
| Live status | `.agents/STATUS.md` |
| Specs and changes | `openspec/` |
| Decisions | `docs/adr/` |
| Optional guides and choices | `.agents/guides.md`, `./agent guides` |
| Skills | `.agents/skills/` |
| Agent sandbox | `.devcontainer/`, `./agent` |
<!-- agent-playbook:end -->
