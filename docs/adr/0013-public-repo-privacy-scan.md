---
status: accepted
date: 2026-12-04
---

# Scan for private data before every merge

## Context and problem

The repo is public. Agents can copy private details (emails, hostnames, tokens) from their context into files.

## Considered options

1. CI scan with gitleaks plus a pattern check
2. Manual review only

## Decision

Chosen option: "CI scan with gitleaks plus a pattern check", because automatic and cheap.

### Consequences

- Good: catches most leaks before they are public.
- Bad: false positives need an allowlist entry.
