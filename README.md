<div align="center">

# Agent Playbook

**How to develop with LLM agents: specs first, clear communication, recorded decisions, proven results.**

[![Release](https://img.shields.io/github/v/release/ulrichlehner/agent-playbook?sort=semver)](https://github.com/ulrichlehner/agent-playbook/releases)
[![CI](https://github.com/ulrichlehner/agent-playbook/actions/workflows/ci.yml/badge.svg)](https://github.com/ulrichlehner/agent-playbook/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Claude Code · Codex · opencode — built on [AGENTS.md](https://agents.md), [Agent Skills](https://agentskills.io) and [OpenSpec](https://github.com/Fission-AI/OpenSpec)

</div>

A playbook that instructs your coding agent how to work: plan changes as specs, talk to you with minimal noise, record hard decisions, follow one set of conventions, and prove that work is done. It is instructions and skills, not a new tool. Where good tools exist (OpenSpec, your harness's sub-agents, GitHub), it uses them ([scope](docs/adr/0022-scope-instructions-not-tooling.md)).

## Install

**Existing project:** ask your agent (Claude Code, Codex, opencode). It installs, merges your existing instructions and conventions, and opens a PR:

```text
Adopt the playbook from https://github.com/ulrichlehner/agent-playbook/blob/main/ADOPT.md
```

**New project, or by hand:** run this in the project root:

```sh
curl -fsSL https://raw.githubusercontent.com/ulrichlehner/agent-playbook/main/install.sh | sh
```

The installer:

- detects your harnesses (or sets up all three),
- adds a short block to your `AGENTS.md`, or creates one,
- adds skills, agent roles, a model tier map and a status file under `.agents/`,
- adds the `./agent` sandbox launcher and runs `openspec init` inside the sandbox,
- **never overwrites your changes.** A file you edited gets a `.playbook-new` copy next to it.

Updates come when you use the project: your agent tells you at session start (once a day) when a new release exists, and the `playbook-update` workflow opens a PR on the next push to the default branch ([ADR 0025](docs/adr/0025-automatic-updates-in-projects.md)). To update by hand, run the same command again. Pin a release with `AGENT_PLAYBOOK_REF=vX.Y.Z` (see [releases](https://github.com/ulrichlehner/agent-playbook/releases)). Options: `--harness claude,codex,opencode`, `--no-openspec`.

## How it works

1. **Specs before code.** Features go through OpenSpec (`propose` → `apply` → `archive`). Hard-to-reverse decisions become [MADR](https://github.com/adr/madr) ADRs.
2. **Your attention is protected.** Messages contain only what you must act on or decide (max 3 items, each with a recommended default). Everything else goes to `.agents/STATUS.md`, your one live overview.
3. **Every answer ends the same way:**
   ```
   ---
   Result:    what is true now
   Needs you: 1. decision or action, with a recommendation
   Next:      what happens next, and who does it
   Links:     PR, file, diagram
   ```
4. **Done means proven.** Agents report the checks they ran. Reviews check the diff against the spec.
5. **One set of conventions.** Conventional Commits, SemVer, short PRs, every review comment answered.
6. **One voice, cheap helpers.** Only the main agent talks to you. When your harness has sub-agents, the instructions say which role and model tier fits a task (`.agents/models.yaml`). The harness runs them; the playbook adds no runtime.

## What you get

| Path | Purpose |
| --- | --- |
| `AGENTS.md` | Short rules, read by every harness. Kept under 60 lines on purpose ([why](docs/adr/0003-minimal-always-loaded-context.md)). |
| `CLAUDE.md` | One line: `@AGENTS.md`. |
| `.agents/skills/` | `orchestrate`, `communicate`, `status`, `verify`, `adr`, `retro`, `pr`, `review-comments`, `github-setup`, `git-hygiene`, plus OpenSpec's skills. |
| `.agents/roles/` | `scout`, `worker`, `reviewer`. The installer turns them into `.claude/agents/` and `.opencode/agents/` files. |
| `.agents/models.yaml` | Tier to model map, per harness. |
| `.agents/STATUS.md` | Live overview: needs you, workstreams, budget. |
| `.agents/glossary.md` | One term, one meaning. |
| `agent`, `.agents/sandbox/`, `.devcontainer/` | Sandbox launcher, image, Codespaces config. |
| `docs/adr/` | Your decisions, MADR template included. |
| `.github/pull_request_template.md` | Short PR template: why, what, checks, closing block. |
| `.github/workflows/playbook-update.yml` | PR with the latest playbook release, on the next push to the default branch. |
| `.github/workflows/pr-dependencies.yml` | Blocks a PR while a PR it depends on (`Depends on #N`) is open. |
| `openspec/` | Specs and change proposals. |

## Optional helpers

You can use the playbook without these. They make the conventions easy to follow.

### Sandbox: nothing on your host

If you want it, all agent tools run in one container image with pinned versions. Your machine needs only a container runtime.

```sh
./agent            # Claude Code in the sandbox
./agent codex      # or Codex, opencode, openspec, any command
./agent shell      # a shell in the sandbox
./agent doctor     # runtime, image, mounts
./agent tidy       # back to an up-to-date main, delete merged branches
```

- **Runtime:** [Apple `container`](https://github.com/apple/container) on macOS (Apple silicon, macOS 26), else Docker or Podman. On a Mac with no runtime, `./agent` offers to install Apple `container` (one confirmation, admin password once).
- **Mounts:** only the project folder and one volume, `agent-home`, that keeps your tool logins. No host home folder, SSH keys or config files.
- **Keys:** `ANTHROPIC_API_KEY`, `CLAUDE_CODE_OAUTH_TOKEN`, `OPENAI_API_KEY`, `OPENROUTER_API_KEY` and `GH_TOKEN` pass through if set. Or log in once inside the sandbox.
- **No local install at all:** open the repo in GitHub Codespaces. `.devcontainer/` uses the same image.

Why: [ADR 0016](docs/adr/0016-sandbox-all-agent-tools.md).

### GitHub setup

One command applies the repo standard: squash-only merges with the PR title (a Conventional Commit) as the commit, a default-branch ruleset with required checks, and Actions allowed to open release PRs.

```sh
./agent github-setup             # log in if needed, show the plan, confirm once, apply
./agent github-setup --dry-run   # only show the plan
```

Everything runs in the sandbox, including `gh` and the GitHub login. The installer offers to run it for you.

Why and details: [ADR 0018](docs/adr/0018-github-repo-standard.md).

## Self-maintenance

This repo updates itself. A weekly GitHub Action checks OpenSpec, Agent Skills, AGENTS.md and the harness docs for changes, and opens a PR when the kit needs an update. A person always merges. In your projects, the `retro` skill turns repeated corrections into checks or rules.

To enable it, pick one:

- **Claude in GitHub Actions**: add the repository secret `CLAUDE_CODE_OAUTH_TOKEN` (run `claude setup-token`, uses your Claude Pro or Max plan) or `ANTHROPIC_API_KEY`.
- **GitHub coding agent**: add no secret. The workflow opens a `self-update` issue each week. Assign it to Copilot, Claude or Codex in the Assignees menu. The agents appear there only with a paid GitHub Copilot plan that has the coding agent turned on. Without one, use the Claude secret above. To assign Copilot automatically, add a user token as the secret `AGENT_ASSIGN_TOKEN` (fine-grained: read and write on actions, contents, issues and pull requests).

Details: [ADR 0020](docs/adr/0020-self-update-via-github-coding-agents.md).

## Decisions

All design decisions are in [docs/adr](docs/adr/README.md).

## Contributing and releases

See [CONTRIBUTING.md](CONTRIBUTING.md). Changes to the kit start as an OpenSpec change in `openspec/changes/`. Commits follow [Conventional Commits](https://www.conventionalcommits.org); [release-please](https://github.com/googleapis/release-please) turns them into [SemVer](https://semver.org) releases and the [CHANGELOG](CHANGELOG.md).

## License

[MIT](LICENSE)
