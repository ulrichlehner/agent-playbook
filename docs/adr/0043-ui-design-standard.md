---
status: accepted
date: 2026-12-04
---

# UI design standard: tokens first, measured accessibility, no silent visual change

## Context and problem

Agents build user interfaces in many projects, and the same problems came back. Token sets covered colours and fonts only, so sizes, spacing and breakpoints drifted. One project ended with about 45 font sizes, 55 spacing values and 11 breakpoints. A breakpoint in a script was one pixel off its CSS twin. Retrofitting a full token set cost days; setting it up first costs hours.

Other defects shipped too. Contrast was judged by eye and failed in hover, focus or the second theme. Focus rings were translucent. Pages scrolled sideways on phones. Fonts shifted the layout when they loaded. Clicks gave no feedback. Agents reported UI work as done from computed styles, not from the page.

Users also need to trust that an update does not change what their customers see without their OK.

## Considered options

1. A stack-agnostic `ui-design` skill with a checklist and a literal check; existing UIs change only step by step with the user's OK
2. Ship a token template and components for one stack
3. Leave UI design to each project

## Decision

Chosen option 1, because the lessons are the same on every stack, and checks hold them better than reminders. Option 2 fits one stack and goes stale. Option 3 is the gap this ADR closes.

- A design brief and a full token set come before the first component. Tokens have one source, a primitive and a semantic layer, and components use semantic tokens only.
- Existing tools come first: the stack's UI kit or theme, and the DTCG token format with a generator when several outputs need the tokens.
- WCAG 2.2 AA is the floor, measured in every theme and state. UI work is verified in a real browser at phone and desktop width.
- A visible change to an existing UI is a breaking change. The agent audits read-only, shows a plan, and asks per visible step. Each step is its own PR with before and after screenshots.
- Migration 0009 only writes the brief and the audit. It changes no UI.

### Consequences

- Good: new UIs start consistent and accessible; defects are caught by checks, not by the user.
- Good: existing projects keep their look until the user agrees to each change.
- Bad: one more skill and a document per UI project. Projects without a UI mark that in one line.
- Bad: `literals.sh` covers colours only. Size and duration literals still need review or a stack linter (for example Stylelint).

## More information

- [Design Tokens Format Module 2025.10](https://www.designtokens.org/tr/2025.10/)
- [WCAG 2.2](https://www.w3.org/TR/WCAG22/)
- Builds on ADR 0010 (prove done), ADR 0030 (migrations) and ADR 0041 (testing).

- Made optional by ADR 0047: this standard is now a guide that a project adopts by choice.
