## ADDED Requirements

### Requirement: Dependencies the check cannot see are skipped
The PR dependency check SHALL fail while a listed dependency is open, and SHALL skip, with a notice, a dependency in another repository that its token cannot read.

#### Scenario: Private repo of another organization
- **WHEN** a PR says "Depends on other-org/private-repo#5" and the token gets 403 or 404 for it
- **THEN** the check passes and its log names the dependency and asks the reviewer to check it

#### Scenario: Unknown PR in the same repo
- **WHEN** a PR says "Depends on #999" and that number does not exist in the repo
- **THEN** the check fails and names the missing number

#### Scenario: Open dependency
- **WHEN** a listed dependency is still open
- **THEN** the check fails, as before
