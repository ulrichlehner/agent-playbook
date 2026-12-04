---
status: accepted
date: 2026-12-04
---

# Prefer diagrams and HTML when they carry the point

## Context and problem

Text is a poor format for flows, architecture and comparisons.

## Considered options

1. Mermaid in Markdown, one self-contained HTML file for large views
2. Text only

## Decision

Chosen option: "Mermaid in Markdown, one self-contained HTML file for large views", because mermaid renders on GitHub and in most editors; HTML handles everything else without a server.

### Consequences

- Good: faster understanding.
- Bad: agents must keep diagrams in sync with text.
