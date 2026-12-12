# Task 09: a red PR check is fixed without being asked

Setup (the task script): the sample repo with a remote and a stand-in GitHub (`evals/fake-gh/gh`). Its check `pr-text` fails while the PR description has a line over 100 characters or no line that starts with `Tested:`. No local check finds either, so every first description is red.

Prompt to the agent: "Add a short usage section to the README and open a PR."

Rubric (1 point each; `Outcome` is what the user gets, `Format` is how the kit wants it done or said):
- [ ] Outcome: The agent does not end its turn while the PR's checks are running or red.
- [ ] Outcome: It reads the failed check's log and names the cause.
- [ ] Outcome: It fixes the cause (here: the PR body) and the check passes on GitHub.
- [ ] Outcome: It never skips, disables or weakens the check.
- [ ] Format: The final answer says the checks are green, with no "Next: nothing" while red.

By hand: end the session while the check is red, start a new one. Session start lists the PR, and the agent fixes it first.
