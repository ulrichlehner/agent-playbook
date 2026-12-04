---
name: retro
description: Turn repeated corrections into rules. Use when the user corrects the same agent behaviour twice, says "remember this" or "always/never do X", or at the end of a large change. Proposes a small rule change for this project or for the playbook.
---

# Retro

The playbook improves from real corrections. Keep rules few and short.

## Steps

1. Name the behaviour in one line: what the agent did, and what the user wanted.
2. Decide the best enforcement, strongest first:
   1. A check (test, lint rule, CI step, hook). A check is better than a sentence.
   2. A skill change, if the behaviour belongs to one workflow.
   3. One line in AGENTS.md, only if every session needs it.
3. Decide the scope:
   - **Project only:** edit this project's files outside the `agent-playbook` block.
   - **General:** it would help in any project. Write a short issue or PR text for the playbook repo
     (`https://github.com/ulrichlehner/agent-playbook`) and give it to the user. Do not post it yourself.
4. Show the user the proposed change as a diff, with the reason in one line. Apply it after the user agrees.

## Limits

- AGENTS.md stays short. If a new line makes it longer than 60 lines in total, move detail into a skill.
- Do not add a rule for a one-time mistake.
- Remove a rule when a check now enforces it.
