## Why

Sandbox pins were bumped by hand through the weekly agent job. Projects had no dependency updates and no security reports. The user wants every pin current without effort, and security reports with little noise (ADR 0036).

## What Changes

- Sandbox pins become visible to Dependabot: `package.json` for the agent tools, an image stage for gitleaks, a digest for the base image.
- This repo: Dependabot for the sandbox and its own workflows, auto-merge on green CI, Grype image scan and OpenSSF Scorecard to the Security tab.
- Kit: `.github/dependabot.yml` (user-owned), `dependabot-automerge` workflow, `github-setup` turns on GitHub security features. Migration 0005.
- CI tests the PR's sandbox, not the published image.

## Impact

- New capability: `dependency-updates`. Modified: `sandbox` (pinned versions).
- Kit: `.agents/sandbox/`, `.github/`, `github-setup`. Repo: workflows, `scripts/check.sh`, `docs/maintenance.md`.
