---
status: accepted
date: 2026-12-04
---

# Keep the Security tab to findings we can act on

Refines [ADR 0036](0036-dependabot-and-security-reports.md).

## Context and problem

The first scans filled the Security tab with about 200 findings. Most were medium or low CVEs in OS packages and in Debian's old build of the GitHub CLI, or Scorecard warnings about unpinned actions and broad token permissions. A tab that full gets ignored, so real findings get lost.

## Considered options

1. Fix the causes, and report only fixable high and critical image findings
2. Report everything and triage by hand in the tab
3. Drop the image scan

## Decision

Chosen option 1, because a short list that only holds real work stays read.

- **Image.** The GitHub CLI comes from its release (checked against the published checksums), not from Debian. `apt-get upgrade` picks up Debian security fixes on each build. npm is pinned in `package.json`, so Dependabot keeps it current.
- **Report.** Grype reports only findings that have a fix and a severity of high or critical (CVSS 7.0 or more). Rebuilding with newer pins clears them.
- **Workflows.** Every action is pinned by commit SHA with the version as a comment; Dependabot updates both. Write permissions move from the workflow to the job that needs them.

### Consequences

- Good: each open finding is work someone can do.
- Bad: medium findings stay invisible until they rise or get a fix rated high. The weekly rebuild with current pins covers most of them anyway.
- Bad: SHA pins are harder to read. The version comment helps.
