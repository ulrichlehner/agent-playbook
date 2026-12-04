<div align="center">

# Agent Playbook

**Talk to one agent. It runs the fleet, keeps you informed, and asks only what matters.**

[![Release](https://img.shields.io/github/v/release/ulrichlehner/agent-playbook?sort=semver)](https://github.com/ulrichlehner/agent-playbook/releases)
[![CI](https://github.com/ulrichlehner/agent-playbook/actions/workflows/ci.yml/badge.svg)](https://github.com/ulrichlehner/agent-playbook/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Claude Code · Codex · opencode — built on [AGENTS.md](https://agents.md), [Agent Skills](https://agentskills.io) and [OpenSpec](https://github.com/Fission-AI/OpenSpec)

</div>

A playbook for developing software with LLM agents. You talk to one agent. It runs a small fleet of cheaper agents, keeps you informed with minimal noise, and plans changes with specs and decision records. All tools run in a sandbox, so nothing is installed on your host.

## Install

In the root of a new or existing project:

```sh
curl -fsSL https://raw.githubusercontent.com/ulrichlehner/agent-playbook/main/install.sh | sh
```

That is all. The installer:

- detects your harnesses (or sets up all three),
- adds a short block to your `AGENTS.md`, or creates one,
- adds skills, agent roles, a model tier map and a status file under `.agents/`,
- adds the `./agent` sandbox launcher and runs `openspec init` inside the sandbox,
- **never overwrites your changes.** A file you edited gets a `.playbook-new` copy next to it.

Run the same command again to update. Pin a release with `AGENT_PLAYBOOK_REF=vX.Y.Z` (see [releases](https://github.com/ulrichlehner/agent-playbook/releases)). Options: `--harness claude,codex,opencode`, `--no-openspec`.

## Sandbox: nothing on your host

All agent tools run in one container image with pinned versions. Your machine needs only a container runtime.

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

## How it works

```mermaid
flowchart LR
  U([You]) <-->|only channel| O[Orchestrator<br/>strong tier]
  O --> S[Scout<br/>fast tier, read-only]
  O --> W[Worker<br/>mid tier, own worktree]
  O --> R[Reviewer<br/>strong tier, read-only]
  O -.keeps current.-> ST[(.agents/STATUS.md)]
  U -.reads anytime.-> ST
```

1. **One voice.** Only the orchestrator talks to you. Workers report to it in a fixed short format.
2. **Cheapest capable model.** Roles name a tier (`strong`, `mid`, `fast`). `.agents/models.yaml` maps tiers to models per harness. Claude is the default; OpenRouter is an option for opencode.
3. **Your attention is protected.** Messages contain only what you must act on or decide (max 3 items, each with a recommended default). Everything else goes to `.agents/STATUS.md`, your one live overview.
4. **Every answer ends the same way:**
   ```
   ---
   Result:    what is true now
   Needs you: 1. decision or action, with a recommendation
   Next:      what happens next, and who does it
   Links:     PR, file, diagram
   ```
5. **Specs before code.** Features go through OpenSpec (`propose` → `apply` → `archive`). Hard-to-reverse decisions become [MADR](https://github.com/adr/madr) ADRs.
6. **Done means proven.** Workers report the checks they ran. Reviewers check the diff against the spec.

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
| `openspec/` | Specs and change proposals. |

## GitHub setup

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
