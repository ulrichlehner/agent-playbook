# Optional helpers

You can use the playbook without these.

## Sandbox: nothing on your host

If you want it, all agent tools run in one container image with pinned versions. Your machine needs only a container runtime.

```sh
./agent            # Claude Code in the sandbox
./agent codex      # or Codex, opencode, openspec, any command
./agent shell      # a zsh shell in the sandbox
./agent doctor     # runtime, image, mounts
./agent tidy       # back to an up-to-date main, delete merged branches
./agent uninstall  # remove the sandbox image and the agent-home volume
```

- **Runtime:** [Apple `container`](https://github.com/apple/container) on macOS (Apple silicon, macOS 26), else Docker or Podman. On a Mac with no runtime, `./agent` offers to install Apple `container` (one confirmation, admin password once).
- **Mounts:** only the project folder and one volume, `agent-home`, that keeps your tool logins. No host home folder, SSH keys or config files.
- **Outside the project:** only the sandbox image and the `agent-home` volume, in the runtime's storage. `./agent uninstall` removes both. Everything else lives in the project folder.
- **Keys:** `ANTHROPIC_API_KEY`, `CLAUDE_CODE_OAUTH_TOKEN`, `OPENAI_API_KEY`, `OPENROUTER_API_KEY` and `GH_TOKEN` pass through if set. Or log in once inside the sandbox.
- **Inside the dev container or Codespaces:** `./agent` runs commands directly, with no nested container.
- **No local install at all:** open the repo in GitHub Codespaces.

Why: [ADR 0016](adr/0016-sandbox-all-agent-tools.md).

## Dev container and editors

`./agent` and your editor use the same image: `.devcontainer/Dockerfile`. It starts from the playbook image and adds your project's tools. Put every dev tool there, never on your host.

- **VS Code:** "Reopen in Container" (Dev Containers extension). **Zed:** open the project, then accept the dev container prompt.
- **Editors need Docker or Podman.** Apple `container` works only for `./agent`.
- **Tasks and debugging:** `.vscode/` and `.zed/` hold the same tasks and debug configs. A check fails when their names differ.
- **Shell:** zsh with Starship, autosuggestions, syntax highlighting and fzf (Catppuccin Mocha). History is kept in `.devcontainer/.history/`, so it survives a rebuild. Personal settings go in your dotfiles or `.devcontainer/zshrc.local`.

Why: [ADR 0035](adr/0035-dev-container-and-editors.md).

## GitHub setup

One command applies the repo standard: squash-only merges with the PR title (a Conventional Commit) as the commit, a default-branch ruleset with required checks, Actions allowed to open release PRs, and GitHub's security features: Dependabot alerts and security updates, secret scanning with push protection, and CodeQL. Findings appear in the repo's Security tab.

```sh
./agent github-setup             # log in if needed, show the plan, confirm once, apply
./agent github-setup --dry-run   # only show the plan
```

Everything runs in the sandbox, including `gh` and the GitHub login. The installer offers to run it for you.

Why and details: [ADR 0018](adr/0018-github-repo-standard.md), [ADR 0036](adr/0036-dependabot-and-security-reports.md).

## GitHub setup

`./agent github-setup` applies the repo standard: squash-only merges with the PR title as commit, a default-branch ruleset with required checks, Actions allowed to open release PRs. It logs in if needed, shows the plan, and asks once. `--dry-run` only shows the plan. Why: [ADR 0018](adr/0018-github-repo-standard.md).

## Installer options

- `--harness claude,codex,opencode`: harnesses to set up. Default: detect, or the last install's choice.
- `--no-openspec`: skip `openspec init`.
- `AGENT_PLAYBOOK_REF=vX.Y.Z`: install a specific [release](https://github.com/ulrichlehner/agent-playbook/releases).
- Run the install command again to update by hand.
