---
status: accepted
date: 2026-12-20
---

# Spend few Actions minutes in private repos

Amends [ADR 0025](0025-automatic-updates-in-projects.md) (when `playbook-update` runs) and [ADR 0034](0034-secret-scan.md) (which pushes `secret-scan` scans).

## Context and problem

In a private repo every job costs Actions minutes, and GitHub rounds each job up to a full minute. GitHub Free includes 2,000 minutes a month for the whole account or organization. A project whose agents merged about 30 PRs a day used its share in two days. The kit's small jobs alone billed one minute per run: on every merge, `secret-scan` scanned the same commits a second time, and `playbook-update` asked for a new release.

## Considered options

1. Run the per-merge jobs only when they can find something new
2. Keep them on every push and leave the minutes to each project
3. Merge all small checks into one job

## Decision

Chosen option 1, because it saves the most minutes without dropping a check.

- `secret-scan` skips the push of a merged PR: its commit message carries `(#N)` (squash) or starts with `Merge pull request #`. The PR run already scanned those commits. A direct push to the default branch is still scanned.
- `playbook-update` runs once a week (Tuesday, the day after release day) and by hand, not on every push. Session start still offers a newer release the day it comes out (ADR 0025).
- Option 3 was rejected for now: the jobs are required checks with fixed names in projects that use `github-setup`.

### Consequences

- Good: two billed minutes less per merge in every project.
- Bad: an idle private project now runs `playbook-update` four times a month (GitHub disables schedules only in idle public repos).
- Bad: a direct push whose message contains `(#` by chance skips the scan; agents never push to the default branch directly.
