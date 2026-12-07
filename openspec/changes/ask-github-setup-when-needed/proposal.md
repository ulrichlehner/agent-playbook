## Why

The user should run `./agent github-setup` only when the repo's GitHub settings actually differ from what the playbook needs, and then be reminded until they run it or say no. Today it is half done:

- The update PR never mentions it. Good.
- Session start compares only one setting with the live repo: CI jobs that run but are not required (`required-checks.sh`). Merge methods, the ruleset rules, the Actions token and the security features are never compared.
- Migrations 0003, 0005 and 0012 tell the agent to ask for `github-setup` every time, even when the setting is already in place.
- A user who does not want a setting (for example a check left optional on purpose) cannot dismiss the reminder. It comes back every day, and the dismissal is nowhere recorded.

## What Changes

- **`github-setup --check`:** read-only. Compares the live repo with the plan that `github-setup` would save (same code path) and prints one line per difference. Prints nothing when the repo matches, or when it cannot read a setting (no `gh`, no login, no admin rights, a plan without rulesets). Replaces `required-checks.sh`.
- **Session start:** runs the check at most once a day and keeps the result, so every session shows it without extra API calls. While differences remain and are not dismissed, the agent offers in its first answer: "Apply now (recommended)" and "Don't ask again". The reminder repeats every session until one of them happens.
- **Dismissal is recorded:** `./agent github-setup --dismiss` (also a menu choice in the interactive run) writes `github-setup dismissed <hash>` to `.agents/playbook.lock`, where the hash covers the current differences. The lock is committed, so the choice holds for every clone. A new difference (a new CI job, a new playbook standard) has a new hash and is asked again.
- **Migrations 0003, 0005, 0012:** drop the "ask the user" step; the session-start check covers it.
- **install.sh:** the first-install hint stays; it also runs only when the check finds differences.

## Impact

- Capability: new `github-settings`. Kit: `github-setup` skill and `setup.sh`, `session-start.sh`, `required-checks.sh` removed, migrations 0003/0005/0012, `install.sh`.
- Migration: none needed; projects get the new behaviour with the update.
- Footprint: 0 tokens on sessions where the repo matches; about +40 on sessions with an open difference (the offer lines). Skill body about the same size.
- No ADR: ADR 0018 (the standard) and ADR 0040 (remind until done) stay; this applies them.
