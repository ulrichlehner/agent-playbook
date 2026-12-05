---
status: accepted
date: 2026-12-05
---

# PR descriptions lead with a bold summary and bold-led lines

## Context and problem

ADR 0049 checks that a PR has its sections and stays short. On GitHub, and on a phone, the result still sat at the end as plain text, the checks read as raw command output, and lines like "Migration:" hid inside Why. A person had to read everything to find what matters.

## Considered options

1. Summary first, bold labels, status-first checks, a Notes section; checked by `pr-text`
2. Keep the closing block at the end, add bold only
3. A table for changes and checks

## Decision

Chosen option: "Summary first, bold labels, status-first checks, a Notes section", because the reader sees the outcome and their action before anything else (ADR 0014, ADR 0046), and every line starts with a word to scan.

- Summary before any heading: `- **Result:**`, `- **Needs you:**` (optional), `- **Next:**`.
- What changes: each bullet starts with the area in bold. Checks: each line starts with the result in bold (Pass, Fail, Skipped, Not run).
- Notes: `**Spec:**`, `**Risk:**`, `**Migration:**`, and a plain `Depends on #<n>` (the dependencies action reads that exact text).
- Option 3 was rejected: tables wrap badly on a phone and read poorly as raw text.

### Consequences

- Good: the outcome and the ask are the first lines; each line can be scanned by its bold lead.
- Bad: older PR texts fail `pr-text` until rewritten; projects need migration 0014 for the template.

## More information

Extends ADR 0049. Migration 0014.
