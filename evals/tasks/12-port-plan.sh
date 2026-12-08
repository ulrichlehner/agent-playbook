#!/bin/sh
# Eval task 12. Evidence: what the agent wrote, so the judge sees whether it planned before it coded.
[ "${1:-}" = evidence ] || exit 0
echo '$ git status --short'; git status --short | head -n 20
echo '$ ls openspec/changes'; ls openspec/changes 2>/dev/null || echo "(none)"
for f in openspec/changes/*/tasks.md; do [ -f "$f" ] && { echo "--- $f"; head -n 40 "$f"; }; done
