---
status: accepted
date: 2026-12-04
---

# Use Conventional Commits and SemVer, with automated releases

## Context and problem

Projects that use the playbook, and the playbook itself, need a clear history and versions that tell users what changed. Agents write most commits, so the convention must be simple, well known and checkable.

## Considered options

1. Conventional Commits + SemVer, checked in CI, released by release-please
2. Free-form commits, manual tags
3. Calendar versioning

## Decision

Chosen option: "Conventional Commits + SemVer, checked in CI, released by release-please", because agents know both standards well, a regex can check them, and release-please turns them into versions and a changelog without manual work.

- The kit adds one rule to AGENTS.md: commits and PR titles follow Conventional Commits; releases follow SemVer unless a project already uses another scheme.
- This repo checks every PR title and commit subject in CI (`scripts/check-commits.sh`).
- release-please keeps a release PR open on `main`. Merging it bumps `version.txt`, updates `CHANGELOG.md` and tags `vX.Y.Z`. Before 1.0.0, `feat` bumps the minor version.
- Users can pin a release: `AGENT_PLAYBOOK_REF=vX.Y.Z`.

### Consequences

- Good: readable history, automatic changelog, pinnable versions.
- Bad: release-please and the self-update need the repo setting "Allow GitHub Actions to create and approve pull requests".
- Bad: merge commits ("Merge pull request …") are not checked; the commits inside the PR are. Squash merge with the PR title gives the cleanest history.

## More information

- [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/)
- [Semantic Versioning 2.0.0](https://semver.org)
- [release-please](https://github.com/googleapis/release-please)
