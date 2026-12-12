# communication Specification

## Purpose

Agents give the user the best overview with the fewest words (ADR 0008, ADR 0014, ADR 0046).

## Requirements

### Requirement: Closing block
Every answer to the user SHALL start with the result and end with one closing block: a blank line, `---`, then a list with "Needs you", "Next" and "Links", each at most once, "Next" always. The playbook block in `AGENTS.md` SHALL show the `---` line and the form of the list lines, so an agent that did not load the `communicate` skill writes the same block.

#### Scenario: Task finished
- **WHEN** the agent reports a finished task
- **THEN** the first sentence states the result
- **AND** the message ends with `Next`, and with `Needs you` and `Links` where they apply
- **AND** nothing follows the closing block

#### Scenario: Clickable choice
- **WHEN** the agent offers clickable options
- **THEN** "Needs you" names the choice once, with the recommended option
- **AND** the question is not asked again as a sentence

### Requirement: Attention budget
A message to the user SHALL contain at most 3 Act or Decide items, and no FYI items.

#### Scenario: Many open points
- **WHEN** more than 3 items need the user
- **THEN** the message shows the 3 most urgent, each with a recommended default
- **AND** the rest are listed under "Needs you" in `.agents/STATUS.md`

### Requirement: Single live overview
The agent SHALL keep `.agents/STATUS.md` current after each finished task.

#### Scenario: Where are we
- **WHEN** the user asks "where are we?"
- **THEN** the answer comes from `.agents/STATUS.md` and links it

### Requirement: Renders everywhere
A reply SHALL use only the plain Markdown subset and ASCII markers of the `communicate` skill, and stay within 15 lines and 150 words before the closing block.

#### Scenario: Raw terminal
- **WHEN** a reply is shown as raw text
- **THEN** it has no HTML, headings, nested lists, wide tables, arrows, check marks or emoji markers
- **AND** `reply-check.sh` passes on it

### Requirement: Guide without docs
The agent SHALL give the user every step they must take in the reply itself, unasked, at the moment it matters, with what to do, why now and what they will see. It SHALL NOT send the user to a doc, README, `--help` or release notes in place of the step.

#### Scenario: A command only the user can run
- **WHEN** the user must log in to GitHub
- **THEN** the reply gives one command, says why it is needed now and what the user will see, and links no manual

#### Scenario: Reply points to docs
- **WHEN** a draft says "see the README for setup"
- **THEN** `reply-check.sh` flags the line

### Requirement: First session greets
On the first session in a clone, session start SHALL tell the agent to open with up to three lines: what the playbook now does for the user and their one next step.

#### Scenario: Right after install
- **WHEN** the user starts the agent the first time after the installer ran
- **THEN** the first answer says what the playbook does for them and what to do next, without being asked

### Requirement: Session start keeps the attention budget
Session start SHALL give the agent at most 3 items to tell the user, most urgent first: a red default branch, red pull requests, security work, then the rest. Further items SHALL go to `.agents/STATUS.md`.

#### Scenario: Five things are pending
- **WHEN** session start finds a red PR, a security alert, a new version, an open guide and settings drift
- **THEN** it prints the first three for the user and one line that the rest is in `.agents/STATUS.md`

### Requirement: Session start is fast and works without GraphQL
Session start SHALL run its GitHub lookups side by side and SHALL use the REST API only, so it works in sessions that refuse GraphQL. Kit scripts SHALL NOT call `gh pr`, `gh issue`, `gh repo` or `gh run`. Where only GraphQL can do a step (resolve a review thread), the script SHALL do the rest and say what it could not do.

#### Scenario: Session without GraphQL
- **WHEN** session start runs where `gh pr list` is refused
- **THEN** it still names the unfinished update PR, the PRs a bot opened and the Dependabot PRs

#### Scenario: Reply where threads cannot be resolved
- **WHEN** `threads.sh done` runs in a session without GraphQL
- **THEN** it posts the reply and says that the thread stays open

### Requirement: A stale status file is flagged
Session start SHALL flag `.agents/STATUS.md` when 5 or more commits came after its last change, or when at least one commit came after it and it is a week old. The agent that finishes an update PR SHALL refresh the file in that commit.

#### Scenario: Only bot updates since adoption
- **WHEN** the status file last changed ten days ago and one update PR merged since
- **THEN** session start tells the agent to refresh the file in its next change

### Requirement: Missing enforcement is said
When `gh` is missing or the hooks cannot reach GitHub, session start SHALL print one line that pull request checks are not watched in this session.

#### Scenario: No gh on the path
- **WHEN** session start runs without `gh`
- **THEN** its output has the line and the agent checks PR state by hand before it calls a PR ready
