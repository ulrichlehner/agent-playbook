# maintenance Specification

## Purpose

Agents do the upgrade work that update bots cannot, and the user only merges (ADR 0044).

These requirements apply where the project adopted the guide (see `guides`, ADR 0047).

## Requirements

### Requirement: Stack list
The project `AGENTS.md` SHALL have a `## Stack` section with one line per runtime, language, framework and major tool: the endoflife.date name and release cycle, the files that set the version, and the upgrade guide if known.

#### Scenario: Adopted project after migration 0010
- **WHEN** migration 0010 is applied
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
