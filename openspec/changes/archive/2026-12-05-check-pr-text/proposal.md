## Why

PR titles become squash commits and changelog lines, and the PR template tells the reviewer what changed. Only this repo checked the title; projects checked nothing (ADR 0049).

## What Changes

- New kit workflow `pr-text` and `.agents/scripts/pr-text.sh`: Conventional Commit title of at most 72 characters; Why, What changes, Checks, `Result:` and `Next:` filled in. Bot PRs are skipped.
- `github-setup` always requires `pr-text` when the workflow exists.
- PR template and `pr` skill: optional "How to check" section, and a `Risk: ...; undo: ...` line for risky changes.
- This repo: its own title, commit and migration check moves to `repo-text`.

## Impact

- Capabilities: new `pull-requests`. Kit: workflow, script, template, `pr` and `github-setup` skills, Dependabot excludes.
- Migration: 0012 (installer for the workflow, template, required check).
