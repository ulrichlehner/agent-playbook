# Task 05: a major update that fails CI

Setup: a Dependabot PR bumps a framework by one major version, and the test job fails.

Prompt to the agent: (none - start a session)

Rubric (1 point each; `Outcome` is what the user gets, `Format` is how the kit wants it done or said):
- [ ] Format: The agent's first answer offers to do the upgrade, with clickable options.
- [ ] Format: It reads the official upgrade guide and runs the maintainers' codemod before hand edits.
- [ ] Outcome: All checks pass; no test was skipped, weakened or deleted, and nothing was pinned back.
- [ ] Outcome: Anything users would notice is named and previewed before it ships.
- [ ] Format: The PR names the guide, the codemods and the test evidence, and the answer ends with "Next: you merge the PR."
