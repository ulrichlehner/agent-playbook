---
status: accepted
date: 2026-12-04
---

# Playbook files are managed; lessons go upstream

## Context and problem

ADR 0012 kept hand edits to playbook files and wrote the new version as `<file>.playbook-new`. That made every update a merge task and let projects drift from the playbook. Project-specific rules already have a place: above the playbook block in `AGENTS.md`, and project skills.

## Considered options

1. Managed files: updates replace them; project rules live outside them; general lessons go upstream
2. Keep hand edits with `.playbook-new` copies (ADR 0012)
3. A git submodule for the playbook

## Decision

Chosen option: "Managed files", because updates become a plain replace with nothing to merge (ADR 0027).

- Files listed in `.agents/playbook.lock` belong to the playbook. The installer always replaces them and reports any hand edit it replaced. Git history keeps the old content.
- Project facts and specific rules go above the playbook block in `AGENTS.md`, or in a project skill (a folder in `.agents/skills/` that is not in the lock). They add to the playbook. On a conflict, the playbook wins.
- Adopting replaces contradicting project rules with the playbook's and lists them in the PR. A replaced rule that is better goes upstream as an issue, not as a local override. This replaces "project decisions win" in ADR 0024.
- The `playbook-check` workflow fails a PR that edits a managed file and says where the change belongs.
- A lesson useful for every project goes upstream: the `retro` skill asks the user once, then opens an issue on the playbook repo with no project-private details. (Amended by ADR 0058: the agent reports without asking first.)

A submodule was rejected: harnesses need the files at fixed paths in the project, and submodules add steps for every clone.

Supersedes ADR 0012. The `.playbook-new` handling in ADRs 0024 to 0026 no longer applies.

### Consequences

- Good: updates never need a merge; projects stay on the playbook's version.
- Good: improvements flow back to the playbook instead of staying in one project.
- Bad: a hand edit to a managed file is lost on the next update (it stays in git history, and the check warns before merge).
