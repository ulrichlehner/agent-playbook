# dependency-updates Specification

## Purpose

Dependencies stay current with no work for the user, and security findings are reported in one place (ADR 0036).

## Requirements

### Requirement: Weekly grouped updates
Dependabot SHALL open at most one grouped PR per ecosystem and week for minor and patch updates. Major updates SHALL come grouped in one separate PR per ecosystem.

#### Scenario: Several tools have new releases
- **WHEN** three sandbox tools release new minor versions in one week
- **THEN** Dependabot opens one PR that bumps all three

### Requirement: Merge on green
Non-major Dependabot PRs SHALL merge automatically when the required checks pass. Major updates SHALL wait for a person.

#### Scenario: Sandbox update passes
- **WHEN** the `sandbox` check builds the image and every tool runs
- **THEN** the PR merges without the user

### Requirement: Security features on
`github-setup` SHALL turn on Dependabot alerts and security updates, secret scanning with push protection, and CodeQL default setup, and SHALL report what the repo cannot use instead of failing.

#### Scenario: Private repo without Advanced Security
- **WHEN** CodeQL default setup is refused
- **THEN** the setup finishes and lists CodeQL as not available
