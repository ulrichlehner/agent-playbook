## ADDED Requirements

### Requirement: Outcome points are counted apart from format points
Every rubric line SHALL be marked `Outcome:` (what the user gets, whatever the method) or `Format:` (how the kit wants it done or said). `evals/run.sh` SHALL record the outcome points and their maximum per run next to the points on the whole rubric, and the summary SHALL show both.

#### Scenario: Run without the kit
- **WHEN** a run without the kit delivers the working change with a test
- **THEN** it wins the outcome points of those lines and loses only format points

#### Scenario: Rubric line without a mark
- **WHEN** a task file has a rubric line that starts with neither mark
- **THEN** the repo checks fail and name the task

#### Scenario: Results from before the split
- **WHEN** the summary reads a results file without outcome columns
- **THEN** it shows `-` for the outcome and the other numbers as before
