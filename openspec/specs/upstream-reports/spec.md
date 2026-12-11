# upstream-reports Specification

## Purpose

Agents in adopting projects report playbook problems to the playbook repo on their own, without project details (ADR 0058).

## Requirements

### Requirement: Agents report playbook problems on their own
When the cause of a problem is in the playbook (a managed script bug, contradicting rules, a missing or wrong skill step, a user correction of playbook behaviour, or the urge to edit a managed file), the agent SHALL run the report without asking the user first, and SHALL tell the user in one line with the link. The script SHALL file the issue only where the user can write to the playbook repo; elsewhere it SHALL print a prefilled link, so that publishing is the user's choice.

#### Scenario: Managed script bug
- **WHEN** a managed check fails because of a bug in the check itself
- **THEN** the agent runs `upstream-report.sh` and its reply has one line with the issue link

#### Scenario: Project of another user
- **WHEN** the user of the project cannot write to the playbook repo
- **THEN** the script files nothing and prints the prefilled link

#### Scenario: Project-only need
- **WHEN** the project needs a rule that only fits this project
- **THEN** the agent adds a project rule and files nothing

### Requirement: Reports are deduplicated
The agent SHALL search existing issues before it files. When one matches, it SHALL add a comment with the new context instead of a new issue.

#### Scenario: Known problem
- **WHEN** an open issue describes the same problem
- **THEN** `upstream-report.sh add <number>` adds a "seen again" comment and no new issue is opened

### Requirement: Reports carry no private details
`upstream-report.sh` SHALL refuse to send a text that has a secret, the project's remote owner or repo name, the git user name or email, the host name, or an absolute project path.

#### Scenario: Project name in the text
- **WHEN** the body names the project's repo
- **THEN** the script exits non-zero, names the finding and sends nothing

### Requirement: Fallback without GitHub access
When the script does not file (no `gh`, no login, no write access to the playbook repo, or `AGENT_PLAYBOOK_REPORTS=link`), it SHALL print a prefilled new-issue link and exit zero.

#### Scenario: Cloud session scoped to the project
- **WHEN** `gh` cannot reach the playbook repo
- **THEN** the agent gives the user the prefilled link in one line

### Requirement: Managed-file edits point to a report
`playbook-check.sh` SHALL end its failure message with the command to revert and report upstream.

#### Scenario: Edited skill
- **WHEN** a managed skill file was edited
- **THEN** the check fails and prints the `upstream-report.sh` command
