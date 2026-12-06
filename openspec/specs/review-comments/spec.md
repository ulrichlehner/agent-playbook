# review-comments Specification

## Purpose

Every review comment on a pull request gets an answer, and its thread is resolved once it is handled (ADR 0021).

## Requirements

### Requirement: A reply closes the thread
The `review-comments` skill SHALL resolve every review thread it replies to, in the same step as the reply (`threads.sh done`). A thread that needs the user's decision SHALL get neither a reply nor a resolve.

#### Scenario: Declined finding
- **WHEN** the agent declines a bot's finding with a reason
- **THEN** it replies and resolves the thread with `threads.sh done`

#### Scenario: Decision for the user
- **WHEN** a finding needs the user's decision
- **THEN** the thread stays open without a reply and the agent asks the user

#### Scenario: Report
- **WHEN** the agent reports on the review
- **THEN** `threads.sh list` shows only threads that wait for the user
