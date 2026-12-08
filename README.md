<picture><source media="(prefers-color-scheme: dark)" srcset="docs/assets/wordmark-dark.svg"><img alt="Agent Playbook" src="docs/assets/wordmark-light.svg" width="320"></picture>

**How to develop with LLM agents: specs first, clear messages, recorded decisions, proven results.**

<picture><source media="(prefers-color-scheme: dark)" srcset="docs/assets/before-after-dark.svg"><img alt="Without the playbook, an agent codes at once, writes walls of text and says done without proof. With it, the agent writes a spec you approve, replies short with a next step, shows its checks, records decisions and keeps one set of conventions." src="docs/assets/before-after-light.svg" width="100%"></picture>

[![Release](https://img.shields.io/github/v/release/ulrichlehner/agent-playbook?sort=semver&style=flat-square&color=ff3e8e)](https://github.com/ulrichlehner/agent-playbook/releases)
[![CI](https://img.shields.io/github/actions/workflow/status/ulrichlehner/agent-playbook/ci.yml?branch=main&style=flat-square&label=CI)](https://github.com/ulrichlehner/agent-playbook/actions/workflows/ci.yml)
[![License](https://img.shields.io/badge/license-MIT-blue?style=flat-square)](LICENSE)

For Claude Code, Codex and opencode. Built on [AGENTS.md](https://agents.md), [Agent Skills](https://agentskills.io) and [OpenSpec](https://github.com/Fission-AI/OpenSpec).

> [!WARNING]
> **Work in progress.** Version 0.x: rules, files and commands still change between releases, sometimes in breaking ways. Try it, but expect changes. Before each update, your agent tells you what it brings.

Instructions and skills that make your coding agent work well. It is not a new tool: it uses OpenSpec, your harness and GitHub ([scope](docs/adr/0022-scope-instructions-not-tooling.md)).

## How it works

<picture><source media="(prefers-color-scheme: dark)" srcset="docs/assets/journey-dark.svg"><img alt="How you use the playbook. Set up once: you ask your agent to adopt it and merge its pull request. Every change: you say what you want, pick Build it on the spec, then merge; your agent writes the spec, builds it, runs the checks and reports with a next step. Updates: GitHub opens the update PR, your agent says what is new and updates your docs, and you merge the PR and approve the content updates." src="docs/assets/journey-light.svg" width="100%"></picture>

You talk and merge. Your agent does the rest. You never need to read a manual or learn OpenSpec, the scripts or the container: your agent runs them and tells you, unasked, what to do and why when a step needs you ([ADR 0059](docs/adr/0059-user-never-needs-the-docs.md)).

Updates come to you as a pull request, and you never run an update yourself. When a new playbook version is out, a small GitHub workflow in your project updates the playbook files on the next push to main and opens the PR "chore(deps): update agent-playbook to ...". At the start of a session, your agent tells you what the new version brings and offers "Update now", which means: merge that PR. If there is no PR yet, or it needs a step the workflow cannot do, your agent runs the update itself and pushes it.

## Why use it

| Principle | What the agent does |
| :-- | :-- |
| **Specs before code** | Plans features with OpenSpec while you just talk: it runs each step and offers clickable choices. Records hard decisions as [ADRs](https://github.com/adr/madr). |
| **Minimal messages** | Tells you only what you must do or decide: max 3 items, each with a recommendation. |
| **Done means proven** | Reports the checks it ran. |
| **One set of conventions** | Conventional Commits, SemVer, short PRs, every review comment answered. |
| **One voice** | Only the main agent talks to you. It plans and reviews; cheaper sub-agents do the work, to save tokens. |

## See it in action

The same request, with and without the playbook. Every answer starts with the result and ends with what needs you and what is next. It reads well in a desktop app and in a plain terminal.

<picture><source media="(prefers-color-scheme: dark)" srcset="docs/assets/chat-dark.svg"><img alt="You ask for a login page. Without the playbook, the agent sends a wall of text and says it should work. With it, you approve a spec first, then get a short report: 24 tests pass, merge the PR, and what is next." src="docs/assets/chat-light.svg" width="100%"></picture>

## Quick start

Tell your agent, in a new or existing project:

```text
Adopt the playbook from https://github.com/ulrichlehner/agent-playbook/blob/main/ADOPT.md
```

It installs, merges your existing instructions and opens a PR. Without an agent, run this in the project root ([options](docs/helpers.md#installer-options)):

```sh
curl -fsSL https://raw.githubusercontent.com/ulrichlehner/agent-playbook/main/install.sh | sh
```

> [!NOTE]
> **Self-contained.** It changes only your project folder. All tools run in a container, not on your computer. To remove it, run `./agent uninstall` and delete the playbook files ([details](docs/helpers.md)).

## Daily use

You never need to learn these. Your agent runs them, or hands you the one you need, when it matters and with the reason. They are here for reference.

| Command | Does |
| :-- | :-- |
| `./agent` | Starts Claude Code in the dev container. Also `./agent codex`, `./agent opencode`. |
| `./agent version` | Shows the installed playbook version, the latest release and pending migrations. |
| `./agent update` | Installs the latest release, then applies pending migrations. |
| `./agent github-setup` | Applies the repo standard and GitHub's security features ([details](docs/helpers.md#github-setup)). |
| `./agent tidy` | Returns to an up-to-date main and deletes merged branches. |
| `./agent help` | Shows a menu of these commands. Each one asks for what it needs, so there are no options to remember ([ADR 0048](docs/adr/0048-interactive-commands.md)). |

**Updates**, from your side: your agent tells you every session that a new version is out and what it brings. You merge the update PR, which the `playbook-update` workflow opened and your agent finished if needed; if GitHub holds its checks, your agent starts them or names the one click ([ADR 0025](docs/adr/0025-automatic-updates-in-projects.md)). If a standard changed, your agent offers in the next session to bring your content up to it; you approve and merge its PR, and a breaking change comes on its own with a preview ([ADR 0030](docs/adr/0030-migrations-for-changed-standards.md)). `./agent update` does the same by hand; your agent runs it when the workflow cannot.

> [!IMPORTANT]
> Playbook files are managed, and updates replace them. Put project rules above the playbook block in `AGENTS.md` or in your own skills.

## Core and guides

The core always applies: how the agent talks, plans, records decisions and proves results. Guides are optional standards that apply only once you choose them, in chat or with `./agent guides` ([how it works](docs/guides.md)):
- [**Testing**](docs/guides.md#testing): unit, integration and end-to-end tests with every change, run in CI.
- [**UI design**](docs/guides.md#ui-design): design tokens, measured accessibility, [UX rules](kit/.agents/skills/ui-design/ux.md) and [pitfalls](kit/.agents/skills/ui-design/pitfalls.md). No visible change without your OK.
- [**Maintenance**](docs/guides.md#maintenance): the agent does the upgrades that update bots cannot.
- [**CI speed**](docs/guides.md#ci-speed): PR checks stay under 10 minutes, without weaker checks.
- [**Dev tooling**](docs/guides.md#dev-tooling): every tool in the dev container, same tasks in VS Code and Zed.

## What it installs


| Path | Purpose |
| :-- | :-- |
| `AGENTS.md`, `CLAUDE.md` | Short rules for every harness (max 60 lines, [why](docs/adr/0003-minimal-always-loaded-context.md)). |
| `.agents/skills/` | Core: `communicate`, `spec-flow`, `write-docs`, `verify`, `adr`, `pr`, `review-comments`, `status`, `retro`, `migrate`, `guides`, `github-setup`, `git-hygiene`, plus OpenSpec's skills. Guides: `testing`, `ui-design`, `maintain`, `ci-speed`, `dev-tooling`. |
| `.devcontainer/` | One container with every dev tool, for agents and editors. |
| `.github/` | PR template, secret scan, PR order check, Dependabot with merge on green CI. |
| `docs/adr/`, `openspec/` | Your decisions and specs. |

## This repository

This repo follows its own playbook: `kit/` is the source, and CI fails if the repo drifts from it ([ADR 0031](docs/adr/0031-the-playbook-follows-itself.md)). **More:** [maintenance](docs/maintenance.md) (Dependabot, weekly tool check) · [decisions](docs/adr/README.md) · [contributing](CONTRIBUTING.md) · [changelog](CHANGELOG.md) · [MIT license](LICENSE)
