---
status: accepted
date: 2026-12-04
---

# Scan every PR for secrets with gitleaks

## Context and problem

Agents write and commit a lot of code, and lessons from projects go upstream to a public repo. A leaked key or token is hard to undo. A sentence in `AGENTS.md` is not enough (ADR 0010: prefer a check).

## Considered options

1. gitleaks in its pinned container image, as a required check, plus a local script
2. The gitleaks GitHub Action (needs a license key for organization repos)
3. GitHub secret scanning only (push protection varies by plan and repo type)

## Decision

Chosen option: "gitleaks in its pinned image", because it needs no key, no setup and no account, and the same tool runs locally in the sandbox.

- The kit's `secret-scan` workflow scans the commits of each PR. Its job `secrets` is a required check (`github-setup`).
- Agents run `.agents/scripts/secret-scan.sh` before each commit, and on the body of an upstream issue before they open it (`retro` skill). The `retro` skill also replaces project names and details with generic words.
- Migration 0003 adds the workflow to adopted projects and scans their history once.

### Consequences

- Good: leaks are caught before merge, in every project, with no configuration.
- Bad: gitleaks has false positives; a finding needs a look. Its built-in rules are tuned to keep them low.
