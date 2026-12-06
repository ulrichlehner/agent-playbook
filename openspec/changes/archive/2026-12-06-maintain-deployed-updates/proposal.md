## Why

A downstream ops repo adopted the `maintain` guide and hit three rules that do not fit it (issue #145). Its services run images pinned to major tags (`image: app:2`), and a scheduled job on the server pulls, rebuilds, health-checks and rolls back. Minor and patch updates already arrive that way, so Dependabot should report majors only, one PR each. Some products (for example a database with a yearly LTS and quarterly rolling majors) have a release scheme Dependabot cannot model, so it proposes a step back in support. And "never write your own update bot" reads as if the deployment's own update job were forbidden.

## What Changes

- **Major-only updates:** when a `## Stack` line names the job that applies minor and patch updates, the project's Dependabot block for that ecosystem ignores minor and patch updates and opens one PR per major (no major group).
- **Whole-dependency ignore:** allowed only when Dependabot cannot model the release scheme, with a comment that gives the reason and a link, and a `## Stack` line so `due.sh` still watches its end of life.
- **Own update bot:** the rule means bumping dependency versions in the repo. A deployed system's own runtime update job (backup, smoke test, rollback) is not meant.

## Impact

- Capabilities: `maintenance`.
- Kit: `maintain` skill only (The stack, Upgrade, When an upgrade cannot be done now, Adopt step 4). No script changes: `due.sh` already reads any `## Stack` line.
- Migration: none. Projects that already follow the stricter rules stay valid; the new cases are opt-in.
