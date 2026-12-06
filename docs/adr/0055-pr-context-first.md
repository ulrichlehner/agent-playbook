---
status: accepted
date: 2026-12-06
---

# PR descriptions open with a context paragraph

## Context and problem

ADR 0053 put the bold Result line first and the Why section below it. A reader who arrives cold, from a notification, a link or the changelog, met the outcome and details before they knew what the PR was about. The context was there, but too late.

## Considered options

1. A short prose paragraph first, replacing Why; then the bold summary
2. Keep Why and add an opening paragraph above the summary
3. Move the `## Why` heading to the top

## Decision

Chosen option: "A short prose paragraph first, replacing Why", because a cold reader needs the situation before the outcome, and one paragraph says it once.

- The paragraph has no heading: 1-3 sentences, 12-60 words, max 3 lines. It names the problem or goal and the area, and links the spec, issue or ADR.
- Then `- **Result:**`, `- **Needs you:**` (optional), `- **Next:**`, and the sections from ADR 0053 without Why.
- `pr-text` fails when the paragraph is missing, too short or too long, or when a list comes before the summary. A fully italic byline line does not count.
- Option 2 says the context twice. Option 3 adds a heading above three lines of text, which costs space on a phone.

### Consequences

- Good: every PR reads well from the first line, also for someone who did not follow the work.
- Bad: open PRs with the old layout fail `pr-text` until their text is edited. The check cannot judge if the paragraph is clear, only that it is there and short.

## More information

Supersedes the opening order of ADR 0053; the rest of its layout stays. Migration 0016.
