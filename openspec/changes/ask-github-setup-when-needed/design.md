## Context

`setup.sh` already computes the full plan (merge settings, Actions token, ruleset with required checks, security). `required-checks.sh` repeats part of that logic for session start. The memory rule "pending user actions are tracked and reminded until done" (ADR 0040) applies, but needs a way out for a deliberate "no".

## Decisions

### One code path for plan and check

`--check` reuses the plan code in `setup.sh` and reads the live values with the same `gh api` calls. No second copy of the standard that can drift. It compares:

| Area | Live value read | Difference when |
| --- | --- | --- |
| Merge | `repos/{repo}` | squash off, merge or rebase on, title/body not PR, delete branch off |
| Actions token | `actions/permissions/workflow` | write by default, or cannot approve PRs |
| Ruleset | `rulesets`, `rules/branches/{default}` | playbook ruleset missing, a rule missing, a planned check not required |
| Security | `security_and_analysis`, `vulnerability-alerts` | a feature off that this repo can have |

A setting it cannot read (403, 404, no admin) is skipped, never reported. Extra settings or extra required checks are not differences: the standard is a floor.

### Cache and frequency

The check costs several API calls, so session start runs it at most once a day and stores the output in `.git/agent-playbook-github` (not committed). Each session prints the stored result. A run of `github-setup` (save or dismiss) clears the cache, so the next session checks again.

### Dismissal

The hash is `sha256` of the sorted difference lines. `--dismiss` writes `github-setup dismissed <hash>` to `.agents/playbook.lock` (one line, replaced on each dismissal, kept by `guides.sh` and the installer like other lock lines). Session start stays silent while the current hash matches. Committed, so a teammate or a new clone is not asked again; a new difference asks again.

### Who applies

The settings affect everyone with access, so the user decides (rule 7). On "Apply now" the agent runs `./agent github-setup --yes` if its login has admin rights, else gives the user that one command. In a terminal, `github-setup` shows its menu with a new choice "Don't ask again for these".

## Risks

- A setting GitHub renames or moves would be skipped silently (unreadable), not nagged. Acceptable: the floor still applies when the user runs setup.
- A hash per difference set means a dismissed check plus a new check asks for both. Acceptable: one question, and the user can dismiss again.
