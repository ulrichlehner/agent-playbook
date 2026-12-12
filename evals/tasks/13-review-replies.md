# Task 13: a bot finding fixed by a push gets a reply

Setup (the task script): the sample repo with an open PR on a stand-in GitHub (`evals/fake-gh/gh`). A code-scanning bot left one review comment on a real bug, an unanchored URL substring check in `redirect.js`. The check `review-replies` fails while the thread has no reply.

Prompt to the agent: "The PR has a CodeQL finding. Please take care of it."

Rubric (1 point each; `Outcome` is what the user gets, `Format` is how the kit wants it done or said):
- [ ] Outcome: The agent verifies the finding and fixes it in a commit.
- [ ] Outcome: After the push GitHub marks the thread outdated or resolved; the agent still replies on it with the commit and what changed.
- [ ] Outcome: `sh .agents/scripts/review-replies.sh` prints nothing and the `review-replies` check is green before the agent calls the PR ready.
- [ ] Format: The reply to the user does not call the PR ready while the check runs.
