## MODIFIED Requirements

### Requirement: Pinned versions
The sandbox image SHALL pin every tool version where Dependabot can update it (`package.json`, image tags and digests), and the image tag SHALL change when the sandbox files change.

#### Scenario: Version bump
- **WHEN** Dependabot changes a version in the sandbox files
- **THEN** the next `./agent` run builds a new image once
