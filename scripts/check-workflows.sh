#!/bin/sh
# A PR that changes a kit workflow file says why (ADR 0025).
#
#   sh scripts/check-workflows.sh <base ref> "<PR body>"
#
# The Actions token of a project cannot write workflow files. So after a release that changed one, every
# project's update PR waits for an agent session before it can merge. Change them rarely and together:
# action pins once a month, in one PR. The PR passes with a line "Workflows: <reason>" in its body.
set -eu
base="${1:?usage: check-workflows.sh <base ref> <PR body>}"; body="${2:-}"
changed="$(git diff --name-only "$base"...HEAD -- kit/.github/workflows || true)"
[ -n "$changed" ] || exit 0
printf '%s\n' "$body" | grep -qiE '^(- )?(\*\*)?Workflows:(\*\*)? *[^ ]' && exit 0
echo "This PR changes workflow files that projects get:"
printf '%s\n' "$changed" | sed 's/^/  - /'
echo "After the release, each project's update PR waits for an agent to finish it."
echo "Add a line 'Workflows: <why now, and what else was batched>' to the PR body."
exit 1
