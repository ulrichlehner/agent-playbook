## Why

The sandbox pins OpenSpec and Dependabot moves it, but nothing refreshes the files `openspec init` generated in a project. After an OpenSpec upgrade a project keeps the old skills (after OpenSpec 2, the removed `/opsx` commands too) until someone runs `openspec update` by hand. Found while moving four adopted projects from OpenSpec 1 to 2.

## What Changes

- Installer: on an update, a project with OpenSpec gets `openspec update` in the sandbox; `openspec init` runs on a first install only, so an update never adds OpenSpec.
- `./agent update` no longer passes `--no-openspec`.
- Update PR: an `OpenSpec:` line when the sandbox's OpenSpec version changes; session start then tells the agent to finish the PR with `./agent update`, as for workflow files.

## Impact

- Capabilities: `installer`. Files: `install.sh`, `kit/agent`, `kit/.agents/scripts/playbook-update.sh`, `kit/.agents/scripts/session-start.sh`, `docs/helpers.md`.
- Migration: none - the next update applies it; projects change nothing by hand.
