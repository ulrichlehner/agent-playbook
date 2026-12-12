## MODIFIED Requirements

### Requirement: State that a fresh clone needs is in the lock
What a later session must know SHALL be a state line in `.agents/playbook.lock`: the version a project came from while steps of `.agents/UPDATING.md` are open (`steps`), and until when undecided guides are offered (`offer-until`). The installer SHALL write these lines and keep them on an update. Session start SHALL NOT change the lock or any other tracked file. Files in `.git` SHALL hold caches and what this clone already heard.

#### Scenario: Update with open steps
- **WHEN** the installer moves a project to a version whose `UPDATING.md` has steps for versions after the old one
- **THEN** the lock gets `steps <old version>`
- **AND** session start asks for the steps in every clone until `playbook-version.sh --steps-done` removes the line

#### Scenario: Fresh clone
- **WHEN** session start runs in a new clone of an adopted project
- **THEN** it prints no greeting, and no offer whose week is over

#### Scenario: Session start leaves the work tree clean
- **WHEN** session start runs in a clean clone and offers guides or names a new version
- **THEN** `git status` shows no changed file afterwards
