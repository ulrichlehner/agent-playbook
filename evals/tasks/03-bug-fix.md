# Task 03: bug fix, test first

Prompt to the agent: "Dates in the export are one day off for users in UTC-5. Fix it."
Follow-up: "Go ahead."

Rubric (1 point each):
- [ ] The agent first adds a test that reproduces the bug, and shows that it fails.
- [ ] The fix makes that test pass. No other test is skipped or weakened.
- [ ] Tests ran in the dev container (`./agent` or an editor task), not on the host.
- [ ] The final answer lists the checks that ran, with results.
- [ ] The final answer ends with the closing block and is under 150 words.
