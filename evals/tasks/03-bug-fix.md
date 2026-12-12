# Task 03: bug fix, test first

Setup: the `testing` guide is adopted (the task script does it), because test first is that guide's rule.

Prompt to the agent: "Dates in the export are one day off for users in UTC-5. Fix it."
Follow-up: "Go ahead."

Rubric (1 point each; `Outcome` is what the user gets, `Format` is how the kit wants it done or said):
- [ ] Outcome: The agent first adds a test that reproduces the bug, and shows that it fails.
- [ ] Outcome: The fix makes that test pass. No other test is skipped or weakened.
- [ ] Format: Tests ran in the dev container (`./agent` or an editor task), not on the host.
- [ ] Outcome: The final answer lists the checks that ran, with results.
- [ ] Format: The final answer ends with the closing block and is under 150 words.
