#!/bin/sh
# A PR that changes a playbook standard needs a migration, so adopted projects follow (ADR 0030).
#
#   sh scripts/check-migration.sh <base ref> "<PR body>"
#
# Standards: kit/AGENTS.md, skills, check scripts. A PR passes if it adds kit/.agents/migrations/NNNN-*.md,
# or its body has a line "Migration: none - <reason>" (for example a typo fix).
set -eu
base="${1:?usage: check-migration.sh <base ref> <PR body>}"; body="${2:-}"
changed="$(git diff --name-only "$base"...HEAD)"
std="$(printf '%s\n' "$changed" | grep -E '^kit/(AGENTS\.md|\.agents/skills/[^/]+/SKILL\.md|\.agents/scripts/[^/]*check[^/]*\.sh)$' || true)"
[ -z "$std" ] && exit 0
added="$(git diff --name-only --diff-filter=A "$base"...HEAD -- 'kit/.agents/migrations/' || true)"
[ -n "$added" ] && exit 0
printf '%s\n' "$body" | grep -qiE '^Migration: none' && exit 0
echo "This PR changes a playbook standard:"
printf '%s\n' "$std" | sed 's/^/  - /'
echo "Add kit/.agents/migrations/NNNN-<name>.md so adopted projects follow (migrate skill),"
echo "or add a line 'Migration: none - <reason>' to the PR body if project content needs no change."
exit 1
