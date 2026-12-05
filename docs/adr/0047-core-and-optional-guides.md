---
status: accepted
date: 2026-12-05
---

# A small core, and optional guides that never block

## Context and problem

The playbook made every standard mandatory: testing, UI design, maintenance, CI speed and dev tooling, each with a migration and a CI check. A project without a UI, or one that cannot set up tests now, still had to apply them. An update then waited on work the project did not need: one project was blocked by the UI design migration. Offers were also easy to miss: a new playbook version showed once a day in one line, without what it brings.

## Considered options

1. A small enforced core, and optional guides that a project adopts by choice
2. Keep every standard mandatory, and let projects skip single migrations
3. Make everything optional

## Decision

Chosen option 1. The core is what makes agents work well everywhere: specs, communication, decisions, proof, conventions, safety, managed files. Testing, UI design, maintenance, CI speed and dev tooling become guides.

- **A guide is a skill** with an "Adopt" section and a check, listed in `.agents/guides.md`. The kit installs every guide, so the agent can read it, but an open or declined guide does nothing: no migration, no CI check, no session-start work.
- **Choices** are `guide <name> <state>` lines in `.agents/playbook.lock` (wanted, adopted, declined). The installer keeps them. A guide with no line is open.
- **Never missed.** Session start lists open guides every session until the user adopts or declines each one. The agent offers them as one multi-select question with the harness's question tool, else a numbered list. `./agent guides` is the same picker in a plain terminal; `./agent update` runs it when guides are open.
- **Checks** of adopted guides run in CI (`guides.sh --check`). A migration that changes a guide has `guide: <name>` and applies only where the guide is adopted.
- **Versions.** Session start shows a newer playbook version in every session until the update, with up to 5 lines on what it brings, from the release notes.
- **Ground truth rebased.** While 0.x with no outside users, the five guide migrations (0004, 0008 to 0011) are removed without a migration path; their steps moved into the guides' "Adopt" sections. Their numbers stay retired, so `migrated` in existing locks stays true.
- Option 2 keeps a skip list per project and still blocks by default. Option 3 loses the shared standard that makes the playbook useful (ADR 0022).

### Consequences

- Good: an update never waits on a standard the project does not need. The user decides once per guide, and is asked until they do.
- Good: `AGENTS.md` is shorter; guide rules load only through their skills.
- Bad: projects differ in which guides they follow. `guides.sh` shows the state of each.
- Supersedes the "mandatory" parts of ADR 0035, 0041, 0043, 0044 and 0045. Their content stands as the content of the guides.
