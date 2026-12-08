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
A pull request in this repo that changes `kit/AGENTS.md`, the `communicate` skill, a skill description or session-start text SHALL carry an `Eval:` line with the result, or `Eval: none - <reason>`. CI SHALL fail without it.

#### Scenario: New rule without an eval
- **WHEN** a PR adds a sentence to `kit/AGENTS.md` and its body has no `Eval:` line
- **THEN** the check fails and names the line it needs

### Requirement: A baseline compares with and without the kit
The repo SHALL hold a committed baseline of all eval tasks with and without the kit, at least 3 runs each, and SHALL renew it before a rule is cut or kept on its numbers.

#### Scenario: Rule under question
- **WHEN** a rule shows no gain in success, tokens or words against the baseline
- **THEN** it is listed as a candidate to remove in the report to the user
