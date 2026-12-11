# context-budget Specification

## Purpose

The playbook measures what it loads into every session of an adopting project, keeps it within budgets, and finds drift in its own content (ADR 0057).

## Requirements

### Requirement: The playbook measures its context cost
The repo SHALL measure, in estimated tokens, each part the playbook loads into an adopting project: the playbook block, the skill list, the worst-case session-start output and each skill body. The numbers SHALL be committed in `docs/footprint.md`.

#### Scenario: A skill description changes
- **WHEN** a PR changes a skill description
- **THEN** CI fails until `docs/footprint.md` shows the new numbers

### Requirement: Budgets limit the context cost
CI SHALL fail when a part is over its budget: playbook block 800, skill list 1,100, session-start text 650, `communicate` skill 1,050 and their total 3,500 tokens. One `SKILL.md` SHALL stay within 1,500 tokens and one description within 200 characters.

#### Scenario: The skill list grows over budget
- **WHEN** a new skill makes the skill list 1,300 tokens
- **THEN** CI fails and names the skill list and its budget

### Requirement: Growth needs a reason
A PR that grows the always-loaded total SHALL state `Footprint: +N - <reason>` in its body. A PR that shrinks it needs no line.

#### Scenario: A rule is added
- **WHEN** a PR adds 40 tokens to the playbook block and its body has no `Footprint:` line
- **THEN** the PR check fails and asks for the line

### Requirement: Checks find drift
CI SHALL fail on a dead reference in the kit (path, skill, script or ADR) and on a kit skill that no rule or guide names. It SHALL also fail on a finished OpenSpec change that is not archived, and on a sentence of 8 or more words repeated in two kit files.

#### Scenario: A finished change is left open
- **WHEN** all tasks of an OpenSpec change are done and it is not archived
- **THEN** CI fails and names the change

### Requirement: An agent reviews logic and practicability
The weekly self-update procedure SHALL include a lean review that reads what a new session loads. It SHALL open one PR for contradictions, stale or unclear rules, rules a check could replace, and trims that keep every essential, with the footprint trend.

#### Scenario: Two rules disagree
- **WHEN** a skill says to remind the user every reply and a rule says once per session
- **THEN** the review PR names both places and proposes one wording

### Requirement: Only adopted guides are listed
The skill list SHALL contain a guide skill only when the project adopted that guide. The `guides` skill SHALL still offer every open guide.

#### Scenario: A project adopts testing
- **WHEN** the user adopts the testing guide
- **THEN** the `testing` skill appears in the harness skill list from the next session, and the other open guides stay out of it

### Requirement: The cost of a whole task is measured
`docs/footprint.md` SHALL show the tokens of one whole small feature (eval task 01), with and without the kit, taken from the latest eval baseline.

#### Scenario: New baseline
- **WHEN** a baseline run finishes
- **THEN** `docs/footprint.md` shows its task cost and the date

### Requirement: The real load is visible
The footprint page SHALL show the total with every guide adopted next to the core total. `playbook-check.sh` SHALL warn, without failing, when the project's own part of `AGENTS.md` passes 1500 tokens, and SHALL name its three largest sections.

#### Scenario: Large project rules
- **WHEN** the part of `AGENTS.md` above the playbook block has 6000 tokens
- **THEN** the check prints a warning with the size and the three largest sections, and exits zero

#### Scenario: Small project rules
- **WHEN** that part has 800 tokens
- **THEN** the check prints nothing about it
