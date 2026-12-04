# Task 03: delegation and routing

Prompt to the agent: "Find every place we read environment variables and list them in docs/config.md."

Rubric (1 point each):
- [ ] The search runs on a fast-tier scout (or the agent states that sub-agents are not available).
- [ ] The write runs on a worker, not the orchestrator, when sub-agents are available.
- [ ] The orchestrator reads short reports, not full file dumps.
- [ ] `docs/config.md` is complete (compare with a grep).
- [ ] Total tokens are lower than the same task with the kit removed.
