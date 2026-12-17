## Why

`github-setup` allows squash merges only and requires a linear history. That breaks a repo that takes over new versions from another project again and again (a fork, a template, a theme). Such an update needs a real merge commit: a squash drops the link to the upstream history, so the next upstream version conflicts in files nobody touched. Today the setup switches merge commits off, `--check` reports a repo that has them on, and running the setup again switches them off again. Nothing warns the user (issue #287).

## What Changes

- **Detect:** `github-setup` suspects an upstream when the repo has an `upstream` remote, GitHub marks it as a fork, or the default branch has merge commits.
- **Ask once, in plain words:** in a terminal, when it suspects an upstream and nothing is recorded yet, it asks "Does this project regularly take over new versions from another project (a fork, a template, a theme)?", recommended answer first, with what each answer means. The menu also offers this choice in any repo, for an upstream the signals miss.
- **Flags for agents and CI:** `--upstream-merges` and `--no-upstream-merges`. Without a terminal, a flag or a recorded answer, a repo that looks like it has an upstream keeps its current merge-commit setting, and the output says so. `--yes` never switches merge commits off there.
- **Remember it:** the answer goes into `.agents/playbook.lock` as `github-setup upstream-merges yes|no`. Updates and `--dismiss` keep it.
- **With upstream merges on:** merge commits are allowed next to squash (squash stays the normal way, title and body as now); the ruleset drops `required_linear_history` and allows the merge method. `--check` accepts this and stays quiet.
- **`pr` skill:** merge a PR that brings in an upstream version with a merge commit and a Conventional Commit title; squash everything else.
- **Guide:** a short "When do I need this?" section in `github-setup/guide.md`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `github-settings`: repos that merge an upstream keep merge commits, asked once and remembered.

## Impact

- Kit: `.agents/skills/github-setup/setup.sh`, `guide.md`, `pr` skill (one line). Installer: keep every `github-setup` line of the lock, not only the last.
- Projects without an upstream: no change. Projects with one get the question at their next `./agent github-setup`.
- Footprint: +1 line in the `pr` skill; the guide is loaded only where adopted.
