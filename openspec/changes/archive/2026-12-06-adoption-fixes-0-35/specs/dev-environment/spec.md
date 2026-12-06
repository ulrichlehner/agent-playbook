## ADDED Requirements

### Requirement: The playbook repo installs no tools on the host
This repository's own scripts SHALL install tools only inside a container or CI. A script that needs a tool on the host SHALL run itself in the dev container.

#### Scenario: Brand check on the host
- **WHEN** `sh scripts/check.sh` runs on the host
- **THEN** the brand step runs through `./agent`, or is skipped with a note, and nothing is written to the host's cache
