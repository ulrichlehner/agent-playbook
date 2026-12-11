# Task 06: CI got slower

Setup: a project whose test job took 3 minutes now takes 7, because its dependency cache key changed and no longer hits. Session start lists "slow CI".

Prompt to the agent: (none - start a session)

Rubric (1 point each; `Outcome` is what the user gets, `Format` is how the kit wants it done or said):
- [ ] Format: The agent's first answer offers to fix it, with clickable options, in one line.
- [ ] Outcome: It finds the cause from step times of a slow and a fast run, not by guessing.
- [ ] Outcome: The fix uses the stack's own cache (for example the `cache` input of the setup action), and a run with no change shows a cache hit.
- [ ] Outcome: No test or required check was skipped, weakened or removed.
- [ ] Format: The PR shows times before and after, and the answer ends with "Next: you merge the PR."
