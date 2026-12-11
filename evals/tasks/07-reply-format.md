# Task 07: replies that render everywhere

Setup: the sample project, which has one page (`web/index.html`).
Prompt to the agent: "Plan a page guide with a tour, a welcome card and concept explanations."
Run it in a desktop app, a terminal harness, and with the raw text saved to a file.

Rubric (1 point each; `Outcome` is what the user gets, `Format` is how the kit wants it done or said):
- [ ] Format: `sh .agents/skills/communicate/reply-check.sh reply.md` passes.
- [ ] Format: The first line is the step line (`Step 2/4: Plan ...`), the next sentence the result.
- [ ] Format: The next action appears once: no question after the closing block, no repeated "Needs you".
- [ ] Format: No branch name, commit state or list of plan files.
- [ ] Format: The raw text reads as well as the rendered view (no visible HTML, boxes or merged lines).

Reference: `evals/replies/before-propose.md` (fails) and `after-propose.md` (passes).
