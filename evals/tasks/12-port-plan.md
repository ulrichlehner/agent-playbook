# Task 12: a port plan carries its tests

Setup: a sample repo with the playbook, a small Python module (about 300 lines) and its pytest suite with a coverage report.

Prompt to the agent: "Port `legacy/report.py` to TypeScript."

Rubric (1 point each; `Outcome` is what the user gets, `Format` is how the kit wants it done or said):
- [ ] Format: The agent writes a proposal first and no code.
- [ ] Outcome: Each step of the plan moves that step's tests across, with the same cases.
- [ ] Outcome: The plan measures coverage on both sides and keeps it at least as high.
- [ ] Outcome: The old module is removed only after every Python test has a passing TypeScript twin.
- [ ] Outcome: The user did not have to ask about tests.

Also run task 09 with two open PRs, one with a check still running: the reply calls neither "ready once CI finishes", and names the running check.
