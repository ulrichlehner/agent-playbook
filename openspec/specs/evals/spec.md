# evals Specification

## Purpose

Eval tasks that run with and without the kit, so a kit change can show that it helps (ADR 0061).

## Requirements

### Requirement: Evals run by one command
`evals/run.sh` SHALL run the given eval tasks headless in a new sample repo, with the kit or with `--no-kit`, and SHALL write per run the rubric points, the tokens used and the words of the final answer to `evals/results/`.

#### Scenario: One task, three runs
- **WHEN** `evals/run.sh 01-small-feature --runs 3` runs
- **THEN** the results file has three rows for the task, each with points, tokens and words

#### Scenario: Without the kit
- **WHEN** the same command runs with `--no-kit`
- **THEN** the sample repo has no playbook files and the rows are marked as the baseline

### Requirement: A change to always-loaded text shows its eval
A pull request in this repo that changes `kit/AGENTS.md`, the `communicate` skill, a skill description or session-start text SHALL carry an `Eval:` line with the result, or `Eval: none - <reason>`. CI SHALL fail without it, and SHALL fail on a result that comes with neither a changed file in `evals/results/` nor a link to the eval run or its comment.

#### Scenario: New rule without an eval
- **WHEN** a PR adds a sentence to `kit/AGENTS.md` and its body has no `Eval:` line
- **THEN** the check fails and names the line it needs

### Requirement: A baseline compares with and without the kit
The repo SHALL hold a committed baseline of all eval tasks with and without the kit, at least 3 runs each, and SHALL renew it before a rule is cut or kept on its numbers.

#### Scenario: Rule under question
- **WHEN** a rule shows no gain in success, tokens or words against the baseline
- **THEN** it is listed as a candidate to remove in the report to the user

### Requirement: Evals in CI stay under a monthly cap
The `evals` workflow SHALL refuse a run when the runs of the current month, counted as 8 USD for a baseline and 2 USD for any other run, would pass the cap. The cap SHALL be 20 USD unless the repository variable `EVALS_MONTHLY_CAP_USD` sets another.

#### Scenario: Cap reached
- **WHEN** the month has two baseline runs and one trial, and a label asks for another baseline
- **THEN** the workflow fails before it calls Claude and names the variable

