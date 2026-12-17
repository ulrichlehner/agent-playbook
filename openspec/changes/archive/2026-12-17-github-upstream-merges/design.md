## Context

`setup.sh` writes the repo settings, the default-branch ruleset and security, and `--check` compares the live repo with that plan. The lock already holds `github-setup dismissed <hash>`. `install.sh` keeps only the last `github-setup` line, and `--dismiss` rewrites all of them.

## Decisions

- **Signals, cheap and local first:** an `upstream` git remote, `.fork` from the repo API, or a merge commit in the first-parent history of the local default branch (with squash-only, normal PRs never make one). Any one is enough to ask. No signal: no question, today's behaviour.
- **Ask only on a signal, offer always:** the question appears before the plan only when a signal fires and nothing is recorded. The menu has one extra entry to switch it, so a template copied by hand still has a way in.
- **Record both answers:** `yes` and `no` both go into the lock, so the question is asked once. The setup writes the line after Save; a flag records it too. Commit the lock.
- **Undecided without a terminal keeps the live setting:** with a signal and no record or flag, the run follows the repo as it is: merge commits on stay on (and the ruleset keeps no linear history), off stays off. `--check` uses the same rule, so it does not nag a repo whose owner turned merge commits on by hand.
- **Ruleset with upstream merges:** `allowed_merge_methods` is `["squash","merge"]` and `required_linear_history` is left out. Drift then requires the other rules and no longer requires linear history.
- **Installer:** keep every `github-setup` line, so a dismissal and the upstream answer both survive.

## Risks

- A merge commit on the default branch can come from an old, unrelated workflow. Then the user gets one question and answers "No"; it is not asked again.
- With merge commits allowed, someone can merge a normal PR with a merge commit. The `pr` skill tells agents not to; release-please still reads its Conventional Commit title.
