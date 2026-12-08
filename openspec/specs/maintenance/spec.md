# maintenance Specification

## Purpose

Agents do the upgrade work that update bots cannot, and the user only merges (ADR 0044).

These requirements apply where the project adopted the guide (see `guides`, ADR 0047).

## Requirements

### Requirement: Stack list
The project `AGENTS.md` SHALL have a `## Stack` section with one line per runtime, language, framework and major tool: the endoflife.date name and release cycle, the files that set the version, and the upgrade guide if known.

#### Scenario: Project that adopted the guide
- **WHEN** the project adopted the `maintain` guide
- **THEN** `AGENTS.md` has a `## Stack` section and no code was upgraded

### Requirement: Due maintenance surfaces at session start
Session start SHALL list, at most once a day, open high or critical security alerts, stack items whose end of life has passed or is less than 6 months away, and slow CI (`ci-speed` capability). It SHALL list open Dependabot PRs as upgrade work for the agent.

#### Scenario: Runtime near end of life
- **WHEN** `## Stack` lists `nodejs 18` and its end of life has passed
- **THEN** `due.sh` prints `- end of life: nodejs 18 since <date>` and the agent offers "Fix now" and "Later"

#### Scenario: Nothing due
- **WHEN** there are no alerts and no stack item is near end of life, or the network is down
- **THEN** `due.sh` prints nothing

### Requirement: Upgrades with official tools, gated by checks
The agent SHALL do one upgrade per PR, follow the official upgrade guide, run the maintainers' codemod or upgrade tool before hand edits, and change every file that sets the version. Every test level and required check SHALL pass. The agent SHALL NOT skip or weaken a test, or pin back silently.

#### Scenario: Major update PR fails CI
- **WHEN** a Dependabot major update PR has a failed check
- **THEN** the agent fixes the code on that branch until all checks pass and asks the user to merge

### Requirement: No silent change for users
An upgrade that changes what users of the project see or do SHALL be explained, previewed and applied only with the user's OK.

#### Scenario: Framework upgrade changes a screen
- **WHEN** an upgrade changes how a page renders
- **THEN** the agent shows before and after screenshots and offers "Preview first", "Apply now" and "Later"

### Requirement: Major-only updates when the project applies minor and patch itself
When a `## Stack` line names the job that applies minor and patch updates, the agent SHALL configure Dependabot for that ecosystem to report major updates only, one PR per major update. Without such a line, the default groups SHALL stay.

#### Scenario: Ops repo with a nightly update job
- **WHEN** `## Stack` has `- postgres 17: compose.yaml; updates: nightly update job (ops/update.sh)`
- **THEN** the `docker` block ignores minor and patch updates and has no major group

#### Scenario: App repo without an update job
- **WHEN** no `## Stack` line names an update job
- **THEN** the block keeps the two groups (minor and patch, major)

### Requirement: Whole-dependency ignore only for unmodelled release schemes
The agent SHALL NOT ignore a whole dependency, unless Dependabot cannot model its release scheme. Such an ignore SHALL carry a comment with the reason and a link, and the dependency SHALL keep a `## Stack` line so its end of life is still reported.

#### Scenario: Database with LTS and rolling majors
- **WHEN** Dependabot proposes a rolling release newer than the current LTS
- **THEN** the agent ignores the dependency with a comment and link, and `due.sh` still watches the LTS through `## Stack`

### Requirement: Deployed update jobs are allowed
The rule against writing an own update bot SHALL apply to bumping dependency versions in the repo, not to a deployed system's own runtime update job.

#### Scenario: Server update job with rollback
- **WHEN** a project has a scheduled job that pulls images, checks health and rolls back
- **THEN** the guide treats it as part of the deployment, and the agent keeps it
