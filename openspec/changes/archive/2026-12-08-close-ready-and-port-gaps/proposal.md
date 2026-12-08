## Why

The first adopting project showed two gaps on 2026-12-08.

1. An agent wrote that PR 122 and PR 123 were "both ready for your review once CI finishes". The `pr` skill says never to call a PR ready while a check runs, but it also says "if a check is still running when you must answer, say so and name it". The agent read that as leave to call the PR ready with a condition. And `before-stop.sh --check` only checks the PR of the current branch, while the message named two PRs from two branches. The Stop hook could not help either: project threads start above the repo, so repo hooks never run, and the reply already left through the harness before the turn ended.
2. A plan to port an 18,000-line Java job to TypeScript said nothing about the tests until the user asked "is it clear that tests and coverage move too?". Nothing in the playbook says a port carries its tests, so the agent planned code only.

## What Changes

- **No conditional "ready":** the `pr` skill says that "ready once CI finishes" counts as calling it ready. While a check runs, the agent writes that the PR is not ready yet and names the check.
- **Check every PR you name:** `before-stop.sh --check [<number>...]` checks the given PRs (default: the current branch's PR) and exits 1 if any is not green. The `pr` skill says to run it for every PR a reply calls ready.
- **Ports carry their tests:** the `spec-flow` skill says a plan that ports, rewrites or migrates code moves the tests with each step, keeps coverage at least as high, and removes the old code only once every old test has a twin.

## Impact

- Capabilities `pull-requests` (one modified, one added requirement) and `spec-flow` (one added requirement). Kit: `before-stop.sh`, `pr` and `spec-flow` skills.
- Migration 0024 (notice only, no project content changes).
- Footprint: about +60 tokens in the `pr` and `spec-flow` skills, loaded on use. The always-loaded context does not grow.
- Proof: `--check` tests with a stub `gh` in `scripts/check.sh` (two PRs, one pending); eval task 12 (port plan names the tests) and a new run of eval 09 where the reply names two PRs.
