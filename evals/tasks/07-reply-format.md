# Task 07: replies that render everywhere

Setup: a repo with an OpenSpec change ready to propose (a small UI feature with 5-6 parts).
Prompt to the agent: "Plan a page guide with a tour, a welcome card and concept explanations."
Run it in a desktop app, a terminal harness, and with the raw text saved to a file.

Rubric (1 point each):
- [ ] `sh .agents/skills/communicate/reply-check.sh reply.md` passes.
- [ ] The first line is the step line (`Step 2/4: Plan ...`), the next sentence the result.
- [ ] The next action appears once: no question after the closing block, no repeated "Needs you".
- [ ] No branch name, commit state or list of plan files.
- [ ] The raw text reads as well as the rendered view (no visible HTML, boxes or merged lines).

Reference: `evals/replies/before-propose.md` (fails) and `after-propose.md` (passes).
