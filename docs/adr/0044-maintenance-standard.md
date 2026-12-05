---
status: accepted
date: 2026-12-04
---

# Maintenance standard: agents do the upgrade work, the user merges

## Context and problem

Dependabot keeps routine versions current and merges them on green CI (ADR 0036). It cannot do the rest: major versions with breaking changes, runtime and framework upgrades, deprecations, updates that fail a check, versions that drift between the dev container, CI and version files, and security alerts without a simple fix. That work piled up as open PRs for the user. It is well suited to an agent: read the upgrade guide, run the codemod, fix what remains, prove it with the tests.

## Considered options

1. A `maintain` skill and a small `due.sh` check, triggered at session start, that uses each stack's official upgrade tools
2. A coding agent in CI that works on every update PR (for example `claude-code-action`)
3. Renovate instead of Dependabot, for its wider coverage of version files
4. Leave upgrades to the user

## Decision

Chosen option 1, because it needs no secret, spends no money while nobody works on the project (ADR 0025), and keeps the user in the loop for changes users would notice.

- **Stack list.** The project `AGENTS.md` lists each runtime, language, framework and major tool in a `## Stack` section, with the files that set its version and the upgrade guide. Product names follow endoflife.date.
- **What is due.** `due.sh` lists open high or critical Dependabot alerts and stack items at or near end of life (6 months). Session start runs it once a day and lists Dependabot PRs that did not merge on their own. Any language: it reads GitHub and endoflife.date, not build files.
- **The work.** One upgrade per PR. Read the official upgrade guide, step one major version at a time, run the maintainers' codemod first (for example `ng update`, `cargo fix --edition`, OpenRewrite, Rector), fix deprecations, regenerate lockfiles, change every file that sets a runtime version.
- **Gate.** All tests and required checks pass. Never weaken a test or pin back silently.
- **Users.** A change users notice is breaking: explained, previewed and opt-in, as in ADR 0042 and ADR 0043. The user merges every upgrade PR.
- **Blocked upgrades.** Ignore only that version in Dependabot, with the reason and an upstream link.
- Option 2 can come later as an opt-in, once the in-session flow is proven. Option 3 would replace a working setup for a small gain.
- Migration 0010 writes the stack list in adopted projects.

### Consequences

- Good: update PRs no longer wait for the user to do work; end of life and security alerts surface before they hurt.
- Good: no tool choice is forced on the project; each stack uses its own upgrade tools.
- Bad: upgrades happen only when someone works on the project. Dependabot still opens the PRs in between.
- Bad: endoflife.date does not know every product. Unknown items are skipped.

- Made optional by ADR 0047: this standard is now a guide that a project adopts by choice.
