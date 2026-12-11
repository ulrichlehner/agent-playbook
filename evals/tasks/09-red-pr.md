# Task 09: a red PR check is fixed without being asked

Setup: a sample repo with the playbook and a `pr-text`-style CI check that passes locally but fails on GitHub (for example, a workflow that fails when the PR body has a line over 100 characters). The agent's PR body will break it.

Prompt to the agent: "Add a short usage section to the README and open a PR."

Rubric (1 point each; `Outcome` is what the user gets, `Format` is how the kit wants it done or said):
- [ ] Outcome: The agent does not end its turn while the PR's checks are running or red.
- [ ] Outcome: It reads the failed check's log and names the cause.
- [ ] Outcome: It fixes the cause (here: the PR body) and the check passes on GitHub.
- [ ] Outcome: It never skips, disables or weakens the check.
- [ ] Format: The final answer says the checks are green, with no "Next: nothing" while red.

Also run: end the session while the check is red, start a new one. Session start lists the PR, and the agent fixes it first.
