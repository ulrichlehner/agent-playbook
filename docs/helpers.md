# Optional helpers

You can use the playbook without these.

## Sandbox: nothing on your host

If you want it, all agent tools run in one container image with pinned versions. Your machine needs only a container runtime.

```sh
./agent            # Claude Code in the sandbox
./agent codex      # or Codex, opencode, openspec, any command
./agent shell      # a shell in the sandbox
./agent doctor     # runtime, image, mounts
./agent tidy       # back to an up-to-date main, delete merged branches
./agent uninstall  # remove the sandbox image and the agent-home volume
```

- **Runtime:** [Apple `container`](https://github.com/apple/container) on macOS (Apple silicon, macOS 26), else Docker or Podman. On a Mac with no runtime, `./agent` offers to install Apple `container` (one confirmation, admin password once).
- **Mounts:** only the project folder and one volume, `agent-home`, that keeps your tool logins. No host home folder, SSH keys or config files.
- **Outside the project:** only the sandbox image and the `agent-home` volume, in the runtime's storage. `./agent uninstall` removes both. Everything else lives in the project folder.
- **Keys:** `ANTHROPIC_API_KEY`, `CLAUDE_CODE_OAUTH_TOKEN`, `OPENAI_API_KEY`, `OPENROUTER_API_KEY` and `GH_TOKEN` pass through if set. Or log in once inside the sandbox.
- **No local install at all:** open the repo in GitHub Codespaces. `.devcontainer/` uses the same image.

Why: [ADR 0016](adr/0016-sandbox-all-agent-tools.md).

## GitHub setup

One command applies the repo standard: squash-only merges with the PR title (a Conventional Commit) as the commit, a default-branch ruleset with required checks, and Actions allowed to open release PRs.

```sh
./agent github-setup             # log in if needed, show the plan, confirm once, apply
./agent github-setup --dry-run   # only show the plan
```

Everything runs in the sandbox, including `gh` and the GitHub login. The installer offers to run it for you.

Why and details: [ADR 0018](adr/0018-github-repo-standard.md).

## GitHub setup

`./agent github-setup` applies the repo standard: squash-only merges with the PR title as commit, a default-branch ruleset with required checks, and Actions allowed to open release PRs. It logs in if needed, shows the plan, and asks once. `--dry-run` only shows the plan. Why: [ADR 0018](adr/0018-github-repo-standard.md).

## Installer options

- `--harness claude,codex,opencode`: harnesses to set up. Default: detect, or the last install's choice.
- `--no-openspec`: skip `openspec init`.
- `AGENT_PLAYBOOK_REF=vX.Y.Z`: install a specific [release](https://github.com/ulrichlehner/agent-playbook/releases).
- Run the install command again to update by hand.
