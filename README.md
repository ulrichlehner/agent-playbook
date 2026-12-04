<div align="center">

# Agent Playbook

**How to develop with LLM agents: specs first, clear communication, recorded decisions, proven results.**

[![Release](https://img.shields.io/github/v/release/ulrichlehner/agent-playbook?sort=semver)](https://github.com/ulrichlehner/agent-playbook/releases)
[![CI](https://github.com/ulrichlehner/agent-playbook/actions/workflows/ci.yml/badge.svg)](https://github.com/ulrichlehner/agent-playbook/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Claude Code · Codex · opencode — built on [AGENTS.md](https://agents.md), [Agent Skills](https://agentskills.io) and [OpenSpec](https://github.com/Fission-AI/OpenSpec)

</div>

Instructions and skills that make your coding agent work well: specs before code, short clear messages, recorded decisions, one set of conventions, and proof that work is done. Not a new tool: it uses OpenSpec, your harness and GitHub ([scope](docs/adr/0022-scope-instructions-not-tooling.md)).

## Install

**Existing project:** tell your agent:

```text
Adopt the playbook from https://github.com/ulrichlehner/agent-playbook/blob/main/ADOPT.md
```

It installs, merges your existing instructions and opens a PR.

**New project:** in the project root, run:

```sh
curl -fsSL https://raw.githubusercontent.com/ulrichlehner/agent-playbook/main/install.sh | sh
```

Playbook files are managed: updates replace them. Project facts and specific rules go above the playbook block in `AGENTS.md` or in your own skills. On a conflict, the playbook wins. Updates come when you use the project: your agent tells you, and a PR opens on the next push to main ([ADR 0025](docs/adr/0025-automatic-updates-in-projects.md)). To update now, run `./agent update` in the project: it installs the latest release and starts your agent to apply pending migrations. When a standard changes, your agent also updates your content, for example your README ([ADR 0030](docs/adr/0030-migrations-for-changed-standards.md)). Options: [installer options](docs/helpers.md#installer-options).

Self-contained: it changes only your project folder. Agent tools run in a container, not on your computer. To remove it, run `./agent uninstall` and delete the playbook files ([details](docs/helpers.md)).

## How it works

1. **Specs before code.** Features go through OpenSpec. Hard decisions become [ADRs](https://github.com/adr/madr).
2. **Minimal messages and docs.** The agent tells you only what you must do or decide, max 3 items, each with a recommendation. Everything else goes to `.agents/STATUS.md`.
3. **Same closing block every time:**
   ```
   ---
   Result:    what is true now
   Needs you: 1. decision or action, with a recommendation
   Next:      what happens next, and who does it
   Links:     PR, file, diagram
   ```
4. **Done means proven.** The agent reports the checks it ran.
5. **One set of conventions.** Conventional Commits, SemVer, short PRs, PR order, every review comment answered.
6. **One voice.** Only the main agent talks to you. It hands simple work to cheaper sub-agents where your harness supports it.

## What you get

| Path | Purpose |
| --- | --- |
| `AGENTS.md`, `CLAUDE.md` | Short rules for every harness (max 60 lines, [why](docs/adr/0003-minimal-always-loaded-context.md)). |
| `.agents/skills/` | `communicate`, `write-docs`, `verify`, `adr`, `pr`, `review-comments`, `status`, `retro`, `migrate`, `github-setup`, `git-hygiene`, plus OpenSpec's skills. |
| `.agents/migrations/` | Steps that bring your content to a new standard. |
| `.devcontainer/` | One container with every dev tool, for agents and editors. Add your tools to its `Dockerfile`. |
| `.vscode/`, `.zed/` | Tasks and debug configs with the same names in both editors. |
| `.agents/STATUS.md`, `.agents/glossary.md` | Live overview; one term, one meaning. |
| `.github/` | PR template, `Depends on #N` check, secret scan, playbook file check, update workflow, Dependabot with merge on green CI. |
| `docs/adr/`, `openspec/` | Your decisions and specs. |

## Optional helpers

- **Sandbox:** `./agent` runs Claude Code, Codex or opencode in the dev container, nothing on your host. [Details](docs/helpers.md).
- **GitHub setup:** `./agent github-setup` applies the repo standard (squash merge, ruleset, required checks). [Details](docs/helpers.md#github-setup).

## This repository

- Follows its own playbook: `kit/` is the source, and CI fails if the repo drifts from it ([ADR 0031](docs/adr/0031-the-playbook-follows-itself.md)).
- Keeps itself current with a weekly check of the tools it builds on ([setup](docs/maintenance.md#enable-it)).
- Decisions: [docs/adr](docs/adr/README.md). Contributing: [CONTRIBUTING.md](CONTRIBUTING.md). Releases: [CHANGELOG](CHANGELOG.md).
- License: [MIT](LICENSE).
