## ADDED Requirements

### Requirement: GitHub login token outlives the session
While the sandbox's git is older than 2.46, the `github-setup` login SHALL ask gh for a non-expiring token, and the `dev-tooling` guide SHALL name `gh auth login --no-expiring` for a login by hand.

#### Scenario: Login with GitHub CLI 2.108 or later
- **WHEN** `./agent github-setup` starts a device login
- **THEN** gh's `expiring_credentials` setting is `disabled` first, so git prints no token warning and no forwarded helper keeps a token that goes stale

#### Scenario: Older GitHub CLI
- **WHEN** gh does not know the setting
- **THEN** the login goes on as before
