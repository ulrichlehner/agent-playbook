# Optional helpers

You can use the playbook without these.

## What only you do

Your agent does the rest, and tells you when one of these is due.

- **Decide:** pick "Build it" on a spec, and choose which guides apply.
- **Merge:** pull requests, the update PR included. Your agent merges nothing unless you tell it to.
- **Repo settings:** run `./agent github-setup` once, if you chose that guide. It needs your GitHub admin rights.
- **Secrets:** add tokens in the GitHub settings, when a workflow you chose needs one.
- **Held checks:** click "Approve workflows to run" on a bot's PR, when your agent cannot start them.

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

`./agent` and your editor use the same image: `.devcontainer/Dockerfile`. It starts from the [playbook image](devcontainer-image.md) and adds your project's tools. Put every dev tool there, never on your host.

- **VS Code:** "Reopen in Container" (Dev Containers extension). **Zed:** open the project, then accept the dev container prompt.
- **Editors need Docker or Podman.** Apple `container` works only for `./agent`.
- **Tasks and debugging** (`dev-tooling` guide, optional): `.vscode/` and `.zed/` hold the same tasks and debug configs. A check fails when their names differ.
- **Shell:** zsh with Starship, autosuggestions, syntax highlighting and fzf (Catppuccin Mocha). History is kept in `.devcontainer/.history/`, so it survives a rebuild. Personal settings go in your dotfiles or `.devcontainer/zshrc.local`.

Why: [ADR 0035](adr/0035-dev-container-and-editors.md).

## GitHub setup

One command applies the repo standard: squash-only merges with the PR title (a Conventional Commit) as the commit, a default-branch ruleset with required checks, Actions allowed to open release PRs, and GitHub's security features: Dependabot alerts and security updates, secret scanning with push protection, and CodeQL. Findings appear in the repo's Security tab.

```sh
./agent github-setup             # log in if needed, show the plan, then apply, adjust or cancel from a menu
./agent github-setup --dry-run   # only show the plan
./agent github-setup --check     # read-only: list what differs from the standard
./agent github-setup --dismiss   # stop the reminder until something new differs
```

Everything runs in the sandbox, including `gh` and the GitHub login. This is the `github-setup` guide: it applies only where you chose it. You are asked only when the live settings differ, once, at session start. If you do not answer, it stays on your list of open actions.

Why and details: [ADR 0018](adr/0018-github-repo-standard.md), [ADR 0036](adr/0036-dependabot-and-security-reports.md).

## Installer options

- `--harness claude,codex,opencode`: harnesses to set up. Default: the last install's choice, else the ones the project has files for, else `claude`.
- `--no-openspec`: skip `openspec init` on a first install and `openspec update` on later ones.
- `AGENT_PLAYBOOK_REF=vX.Y.Z`: install a specific [release](https://github.com/ulrichlehner/agent-playbook/releases).
- Update by hand: `./agent update`, or run the install command again.
