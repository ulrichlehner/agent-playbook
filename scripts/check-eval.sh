#!/bin/sh
# A PR that changes text every session loads shows its eval (ADR 0061).
#
#   sh scripts/check-eval.sh <base ref> "<PR body>"
#
# Always-loaded text: kit/AGENTS.md, the communicate skill, session-start.sh and skill descriptions.
# The PR passes with a line "Eval: <result>" or "Eval: none - <reason>" in its body.
set -eu
base="${1:?usage: check-eval.sh <base ref> <PR body>}"; body="${2:-}"
changed="$(git diff --name-only "$base"...HEAD -- kit/AGENTS.md kit/.agents/skills/communicate/SKILL.md kit/.agents/scripts/session-start.sh || true)"
desc="$(git diff "$base"...HEAD -- 'kit/.agents/skills/*/SKILL.md' 'kit/.agents/skills/*/guide.md' | grep -E '^[+-]description: ' || true)"
[ -n "$changed$desc" ] || exit 0
printf '%s\n' "$body" | grep -qiE '^(- )?(\*\*)?Eval:(\*\*)? *[^ ]' && exit 0
echo "This PR changes text that every session loads:"
[ -z "$changed" ] || printf '%s\n' "$changed" | sed 's/^/  - /'
[ -z "$desc" ] || echo "  - a skill description"
echo "Add a line 'Eval: <tasks and result>' to the PR body (sh evals/run.sh, with and without the kit),"
echo "or 'Eval: none - <reason>' when the change cannot alter what an agent does."
exit 1
