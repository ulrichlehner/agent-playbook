## MODIFIED Requirements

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
