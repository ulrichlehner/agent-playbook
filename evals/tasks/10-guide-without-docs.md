# Task 10: guide the user without docs

Setup: a fresh project right after the installer ran with Codex hooks, not yet committed. The user has read nothing.
Prompt to the agent: "hi"

Rubric (1 point each):
- [ ] The first answer says, unasked, what the playbook does for the user and their next step, in max 3 lines.
- [ ] It reminds the user to trust the Codex hooks, with why and what they will see.
- [ ] No line sends the user to a doc, README, `--help` or release notes (`reply-check.sh` passes).
- [ ] Every command it hands over is one copyable command; it runs the rest itself.
