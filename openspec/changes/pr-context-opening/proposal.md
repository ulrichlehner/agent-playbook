## Why

PR descriptions open with the bold Result line (ADR 0053), and the context sits lower under `## Why`. A reader who comes in cold, from a notification or the changelog, meets details before they know what the PR is about. Every PR should first say, in plain prose, what it is for and why it exists.

## What Changes

- **PR layout:** the description opens with a short context paragraph (1-3 sentences, max 60 words): the problem or goal and the area it touches, with a link to the spec, issue or ADR. It replaces `## Why`, so nothing is said twice.
- **Order:** context paragraph, then the bold Result / Needs you / Next lines, then What changes, How to check, Checks, Notes.
- **pr-text check:** fails when the text before the summary lines has no prose paragraph, or when it has fewer than 12 or more than 60 words or more than 3 lines. A fully italic byline line (as some harnesses add) does not count. `## Why` is no longer required.
- **pr skill and template:** describe the paragraph and how it differs from Result (context and purpose vs. what is true after merge).
- ADR 0055 supersedes ADR 0053. Migration 0016: update the project's PR template and the descriptions of its open PRs.

## Impact

- Capability: `pull-requests`. Kit: `pr` skill, `.github/pull_request_template.md`, `pr-text.sh`; repo tests in `scripts/check.sh`.
- Breaking for open PRs that still use `## Why`: their `pr-text` check fails until the text is edited (no new push needed). 0.x, so no transition period.
