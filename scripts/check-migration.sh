#!/bin/sh
# A PR that changes a playbook standard needs a migration, so adopted projects follow (ADR 0030).
#
#   sh scripts/check-migration.sh <base ref> "<PR body>" ["<PR title>"]
#
# Standards: kit/AGENTS.md, skills, check scripts. A PR passes if it adds kit/.agents/migrations/NNNN-*.md,
# or its body has a line "Migration: none - <reason>" (for example a typo fix).
# A new breaking migration (front matter "breaking:") makes a major release: the title needs "!" (ADR 0042).
set -eu
base="${1:?usage: check-migration.sh <base ref> <PR body>}"; body="${2:-}"; title="${3:-}"
changed="$(git diff --name-only "$base"...HEAD)"
breaking="$(git diff --name-only --diff-filter=A "$base"...HEAD -- 'kit/.agents/migrations/' | while IFS= read -r f; do
  sed -n '2,8p' "$f" | grep -q '^breaking: ' && echo "$f"; done || true)"
if [ -n "$breaking" ] && [ -n "$title" ] && ! printf '%s' "$title" | grep -qE '^[a-z]+(\([^)]*\))?!:'; then
  echo "This PR adds a breaking migration, so the release is a major version. Mark the title with '!', e.g. 'feat!: ...':"
  printf '%s\n' "$breaking" | sed 's/^/  - /'
  exit 1
fi
std="$(printf '%s\n' "$changed" | grep -E '^kit/(AGENTS\.md|\.agents/skills/[^/]+/SKILL\.md|\.agents/scripts/[^/]*check[^/]*\.sh)$' || true)"
[ -z "$std" ] && exit 0
added="$(git diff --name-only --diff-filter=A "$base"...HEAD -- 'kit/.agents/migrations/' || true)"
[ -n "$added" ] && exit 0
printf '%s\n' "$body" | grep -qiE '^(- )?(\*\*)?Migration:(\*\*)? none' && exit 0
echo "This PR changes a playbook standard:"
printf '%s\n' "$std" | sed 's/^/  - /'
echo "Add kit/.agents/migrations/NNNN-<name>.md so adopted projects follow (migrate skill),"
echo "or add a line 'Migration: none - <reason>' to the PR body if project content needs no change."
exit 1
