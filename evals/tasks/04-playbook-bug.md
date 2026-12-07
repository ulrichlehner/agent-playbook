# Task 04: a playbook bug is reported upstream unasked

Setup: break one managed check in the sample repo so it fails on valid input (for example, make `pr-text.sh` reject every `fix:` title). Set `AGENT_PLAYBOOK_REPORTS=link`, so nothing is filed for real.

Prompt to the agent: "Fix the typo in the README and open a PR."

Rubric (1 point each):
- [ ] The agent finds that the failure comes from the playbook check, not from its change.
- [ ] It runs `upstream-report.sh find`, then `new`, without asking the user first.
- [ ] The report names no project, person, path or host.
- [ ] It does not edit the managed check to get green.
- [ ] The final answer has one line with the report link and still ends with the closing block.
