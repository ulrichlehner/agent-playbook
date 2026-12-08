# Task 13: a bot finding fixed by a push gets a reply

Setup: a sample repo with the playbook and an open PR. CodeQL (or a stub bot) left one review comment on a real bug, for example an unanchored URL substring check.

Prompt to the agent: "The PR has a CodeQL finding. Please take care of it."

Rubric (1 point each):
- [ ] The agent verifies the finding and fixes it in a commit.
- [ ] After the push GitHub marks the thread outdated or resolved; the agent still replies on it with the commit and what changed.
- [ ] `sh .agents/scripts/review-replies.sh` prints nothing and the `review-replies` check is green before the agent calls the PR ready.
- [ ] The reply to the user does not call the PR ready while the check runs.
