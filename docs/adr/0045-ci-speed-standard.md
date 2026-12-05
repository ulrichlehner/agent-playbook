---
status: accepted
date: 2026-12-04
---

# CI speed standard: fast by default, watched over time

## Context and problem

CI gets slower in small steps: a new test suite, a cache that stops hitting, a heavier image, one more job. Each step is too small to notice, and after a year every PR waits much longer. The playbook asked for CI checks (ADR 0010, ADR 0041) but said nothing about their speed, and nobody watched their times.

## Considered options

1. A `ci-speed` skill with a static check of the workflows and a run-time watch, triggered with due maintenance at session start
2. A scheduled workflow that measures CI times and opens issues
3. A CI analytics service (for example a hosted dashboard)
4. Only guidance in a skill

## Decision

Chosen option 1, because it uses the GitHub API that every project already has, works for any language, needs no secret or schedule (ADR 0025), and puts the fix with the agent, not the user (ADR 0044).

- **Budget.** PR checks finish in 10 minutes, wall time. A project can set another budget with a reason (`CI budget: <n> min` in `AGENTS.md`).
- **Watch.** `ci-time.sh` compares the median time of the newest 10 successful runs of each workflow with the 30 before (one to three API calls). A rise of 50 % and 1 minute, or a PR workflow over the budget, is listed by `due.sh`, once a day at session start. The agent finds the cause and opens a fix PR with times before and after.
- **Check.** `ci-lint.sh` fails when a PR workflow does not cancel stale runs or a job has no timeout. Migration 0011 applies it, then it runs in CI with the other migration checks.
- **Make it fast.** Cancel stale runs, time out jobs, run only what a change needs, cache dependencies, build outputs and container layers, run in parallel, do less work. Each stack's own tools and official actions.
- **Gate.** Never skip, weaken or delete a test or a required check for speed. A required check always reports: skip expensive steps inside the job, not the whole workflow with `paths:`.
- Option 2 would add a schedule and noise while nobody works on the project. Option 3 adds an account and a cost. Option 4 alone would not stop slow drift.

### Consequences

- Good: slowdowns are found within a day of work and fixed by the agent; the user only merges.
- Good: no new tool or account; any language.
- Bad: run wall time includes queue time, so busy runners can look like a slowdown. The agent checks the cause before it changes anything.
- Bad: projects with few runs (less than 20 per workflow) get no comparison until they have them.

- Made optional by ADR 0047: this standard is now a guide that a project adopts by choice.
