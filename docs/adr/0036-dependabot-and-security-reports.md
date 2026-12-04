---
status: accepted
date: 2026-12-04
---

# Dependabot and GitHub security features for updates and reports

## Context and problem

The sandbox image pins every tool, and a weekly agent job bumped them by hand. Projects had no dependency updates and no vulnerability reports. The user wants every pin current without effort, and security reports, with little noise. The sandbox image is public, so its contents need a regular scan.

## Considered options

1. Dependabot and GitHub's own security features, plus Grype and OpenSSF Scorecard for this repo
2. Renovate (one tool for every pin, but an app to install and a large config)
3. Keep the agent self-update for all pins

## Decision

Chosen option: "Dependabot and GitHub's own features", because they are built into GitHub, need no account or app, and are free on public repos.

- **Pins visible to Dependabot.** The agent tools move from `RUN npm install` arguments to `.agents/sandbox/package.json`; gitleaks comes from its official image in a build stage; the base image is pinned by digest. Only Starship stays an `ARG`, so the self-update still tracks it.
- **Low noise.** At most two PRs per ecosystem and week: one for minor and patch updates, one for major updates (refined the same day, after the first run opened one PR per major update). `dependabot-automerge` merges non-major updates when the required checks pass. In this repo the `sandbox` check builds the image and runs every tool, so a merged update is proven. Sandbox updates use `fix(deps)`, so each one ships a release and a new image.
- **Projects.** The kit adds `.github/dependabot.yml` (theirs to edit; the playbook workflows are excluded because updates replace them) and the merge workflow. `github-setup` turns on Dependabot alerts and security updates, secret scanning with push protection, and CodeQL default setup, and skips what a private repo cannot use.
- **This repo.** Grype scans the sandbox image weekly and on change; Scorecard rates the repo. Both report to the Security tab and never block a PR. Trivy was not chosen: its GitHub Action was compromised in 2026.
- The dogfood check ignores `.agents/sandbox/` pins, because Dependabot updates the kit copy only.

### Consequences

- Good: every pin except Starship stays current without anyone acting; security findings show in one place.
- Bad: an auto-merged update can still break something the checks do not cover. The `sandbox` check runs every tool to keep that small.
- Bad: this repo's installed `.agents/sandbox/` lags the kit until the next install.
