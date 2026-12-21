## ADDED Requirements

### Requirement: GitHub login that works in every project
The GitHub login the playbook starts SHALL ask for a token that does not expire. All projects on a machine share the login volume, and the gh or git in an older project's image cannot renew an expiring token.

#### Scenario: Two projects on different playbook versions
- **WHEN** the user logs in through `./agent github-setup` in an updated project
- **THEN** git over HTTPS keeps working in a project whose image has an older gh, without a new login
