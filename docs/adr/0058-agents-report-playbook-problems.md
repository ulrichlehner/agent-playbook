---
status: accepted
date: 2026-12-07
---

# Agents report playbook problems upstream on their own

## Context and problem

ADR 0028 sends general lessons upstream through the `retro` skill, which asks the user once. In practice that path rarely ran. `retro` fired only on repeated user corrections, and a broken managed script, contradicting rules or a harness that beats a rule triggered nothing. Agents worked around the problem in the project, and the next project hit it again. Users of adopting projects do not know the mechanism exists, so they never ask for it. Soft rules lose to a harness that says "act now" (ADR 0051).

## Considered options

1. The agent files an issue itself through one script with a privacy gate, and tells the user after
2. Keep asking the user before each report
3. The agent opens a PR on the playbook repo

## Decision

Chosen option: "files an issue itself", because the user should not have to think about it, and a script can enforce privacy better than care can.

- Triggers: a managed script bug, contradicting rules or a rule a harness beats, a missing or wrong skill step, a user correction of playbook behaviour, an urge to edit a managed file. Not project-only needs.
- `.agents/scripts/upstream-report.sh` searches for duplicates, refuses text with a secret, the project's owner or repo name, the git identity, any email, the host name or an absolute path, then opens an issue or adds a "seen again" comment.
- Without GitHub access it prints a prefilled issue link; that is the only case where the user acts. `AGENT_PLAYBOOK_REPORTS=link` always does that.
- Rule 7 ("ask before you publish") does not cover a report made through the script.
- `playbook-check.sh` names the script when it finds an edited managed file. Session start in the playbook repo lists open reports.

Issue, not PR: an agent in a project does not see the playbook's source layout, ADRs, migrations or budgets, and a PR from there would skip the spec gate and need push rights. An issue needs only read access and becomes input for the maintainer's `spec-flow`.

### Consequences

- Good: problems reach the playbook from every project, counted by "seen again" comments, without the user's attention.
- Bad: some reports will be project problems. Triage closes them with a reason.
- Bad: the gate blocks known identifiers, not every private word. The skill still asks for the general case only.

## More information

Supersedes the "asks the user once" part of [ADR 0028](0028-managed-playbook-files.md). Plan: `openspec/changes/report-playbook-gaps`.
