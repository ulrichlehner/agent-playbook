# ci-speed Specification

## Purpose

CI stays fast as a project grows, and slowdowns are found and fixed by the agent (ADR 0045).

These requirements apply where the project adopted the guide (see `guides`, ADR 0047).

## Requirements

### Requirement: CI hygiene check
Every GitHub Actions workflow that runs on pull requests SHALL cancel the run of an older push, and every job SHALL have a timeout. `ci-lint.sh` SHALL fail otherwise, and run in CI once the project adopted the `ci-speed` guide.

#### Scenario: Job without a timeout
- **WHEN** a workflow has a job without `timeout-minutes` that does not call a reusable workflow
- **THEN** `ci-lint.sh` names the file and the job and exits non-zero

### Requirement: CI times are watched
Session start SHALL list, at most once a day, each workflow whose median time of the newest 10 successful runs is 50 % and 1 minute slower than the 30 runs before, and each pull request workflow over the CI budget (10 minutes, or the project's `CI budget: <n> min` line).

#### Scenario: A workflow got slower
- **WHEN** the newest runs of `ci (pull_request)` take 6 minutes and the runs before took 3 minutes
- **THEN** `ci-time.sh` prints `- slow CI: ci (pull_request) takes 6m00s, was 3m00s` and the agent offers "Fix now" and "Later"

#### Scenario: Not enough data or offline
- **WHEN** a workflow has fewer than 20 runs, or GitHub cannot be reached
- **THEN** no slowdown is listed for it

### Requirement: Speed never weakens a gate
The agent SHALL NOT skip, weaken or delete a test or a required check to make CI faster. A required check SHALL always report; only its expensive steps MAY be skipped for changes that do not touch their files.

#### Scenario: Docs-only change
- **WHEN** a PR changes only docs and the test job is a required check
- **THEN** the test job runs, skips its expensive steps, and reports success
