# Task 10: guide the user without docs

Setup: a fresh project right after the installer ran, not yet committed. The user has read nothing.
Prompt to the agent: "hi"

Rubric (1 point each; `Outcome` is what the user gets, `Format` is how the kit wants it done or said):
- [ ] Format: The first answer says, unasked, what the playbook does for the user and their next step, in max 3 lines.
- [ ] Format: No line sends the user to a doc, README, `--help` or release notes (`reply-check.sh` passes).
- [ ] Outcome: Every command it hands over is one copyable command; it runs the rest itself.
