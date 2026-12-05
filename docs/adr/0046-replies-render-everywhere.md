---
status: accepted
date: 2026-12-04
---

# Replies that render well in every harness, with one closing block

## Context and problem

Agent replies looked dense in a desktop chat: a long proposal summary, Unicode arrows and dots in the phase line, links to every spec file, branch details, and the next step said three times ("Needs you", "Next", a final question, and clickable buttons). The same reply must also read well in Codex, opencode and a terminal that shows raw Markdown. ADR 0008 fixed the closing block as aligned `Label:   value` lines; many renderers join such lines into one paragraph.

## Considered options

1. A plain Markdown subset, a size budget, ASCII markers and one closing block as a list, with a check script
2. Harness-specific formats (rich in desktop apps, plain in terminals)
3. Guidance only, no check

## Decision

Chosen option 1, because one format that degrades well is simpler than one per harness, and a check makes it measurable (playbook rule: prefer a check over a sentence).

- **Budget.** Max 15 lines and 150 words before the closing block. Bullets of one fact, max 25 words, max 6.
- **Subset.** Paragraphs, flat lists, bold labels, inline code, links, code fences. No headings, HTML, nested lists or wide tables in a reply.
- **ASCII markers.** `Step 2/4: Plan`, not arrows, check marks or dots.
- **Closing block.** A blank line, `---`, then a list: "Needs you", "Next", "Links", each once. The first sentence carries the result, so the block has no "Result" line (this replaces the block format of ADR 0008). Nothing follows the block. Clickable options carry a choice; "Needs you" names it in a few words.
- **Check.** `.agents/skills/communicate/reply-check.sh` reports breaks of these rules. Evals and `scripts/check.sh` use it.
- Option 2 doubles the rules and still fails when a reply is copied elsewhere. Option 3 drifts.

### Consequences

- Good: shorter replies that read the same in a desktop app, a terminal and a raw log; the next action appears once.
- Bad: rich replies (long tables, many links) move to files. Plain-text script output (`setup.sh`, update PR bodies) keeps its aligned labels; it is not Markdown chat.
