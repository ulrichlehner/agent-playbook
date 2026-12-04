# Evals

A kit change must show that it helps. These tasks measure that, in the spirit of ADR 0003 and ADR 0010.

## How to run (manual for v0.1)

1. Create a small sample repo (or use one of yours) and install the kit from the branch under test:
   `AGENT_PLAYBOOK_REF=<branch> sh install.sh`
2. Run each task in `tasks/` in a fresh session of each harness you care about. Run each task 3 times.
3. Score each run with the rubric in the task file. Record tokens used and wall time.
4. Compare with the same runs on `main`. Report the deltas in the PR.

## What we measure

| Metric | Why |
| --- | --- |
| Task success (rubric) | Does the kit help agents finish the work? |
| Tokens / cost | Does it save money (routing, short context)? |
| Words in the final answer | Does it protect the user's attention? |
| Closing block present and correct | Does the communication contract hold? |
| Questions asked that a default could answer | Over-asking is noise. |

Automating these runs is a planned change (`openspec/changes/`).
