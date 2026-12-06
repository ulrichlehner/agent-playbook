## ADDED Requirements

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
