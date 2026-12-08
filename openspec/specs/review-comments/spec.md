# review-comments Specification

## Purpose

Every review comment on a pull request gets an answer, and its thread is resolved once it is handled (ADR 0060).

## Requirements

### Requirement: A reply closes the thread
The `review-comments` skill SHALL reply on every review thread it handles and resolve it in the same step (`threads.sh done`). A thread that GitHub resolved by itself (outdated, or a bot finding fixed by a push) SHALL still get a reply. A thread that needs the user's decision SHALL get neither a reply nor a resolve. A security finding the agent fixes SHALL be answered as Fixed; only declining or dismissing one needs the user.

#### Scenario: Declined finding
- **WHEN** the agent declines a bot's finding with a reason
- **THEN** it replies and resolves the thread with `threads.sh done`

#### Scenario: Bot finding fixed by a push
- **WHEN** the agent fixes a code-scanning finding and GitHub resolves the thread after the push
- **THEN** the agent still replies on the thread with the commit and what changed

#### Scenario: Decision for the user
- **WHEN** a finding needs the user's decision
- **THEN** the thread stays open without a reply and the agent asks the user

#### Scenario: Report
- **WHEN** the agent reports on the review
- **THEN** `review-replies.sh` lists only threads that wait for the user

### Requirement: Unanswered threads are found
`.agents/scripts/review-replies.sh [<pr>]` SHALL list every review thread of the PR whose comments are all by the first commenter, resolved or not, and exit 1 if there is one. It SHALL use only the REST API.

#### Scenario: Resolved without a reply
- **WHEN** a thread was resolved but nobody replied
- **THEN** the script lists it and exits 1

#### Scenario: All answered
- **WHEN** every thread has a reply from someone other than its first commenter
- **THEN** the script prints nothing and exits 0

### Requirement: Ready means answered
`before-stop.sh` (Stop hook, `--check` and `--list`) SHALL treat a PR with an unanswered review thread as not ready, and a required CI check `review-replies` SHALL fail while one exists. A reply SHALL rerun the check.

#### Scenario: Agent calls a PR ready with a silent thread
- **WHEN** the agent runs `before-stop.sh --check` on a PR with an unanswered thread
- **THEN** it exits 1 and names the thread and the `review-comments` skill

#### Scenario: Reply turns the check green
- **WHEN** the agent replies on the last unanswered thread
- **THEN** the `review-replies` check reruns and passes
