#!/bin/sh
# Check that commit subjects (and an optional PR title) follow Conventional Commits (ADR 0017).
# Usage: sh scripts/check-commits.sh <base-ref> [<pr-title>]
set -eu
base="${1:-origin/main}"
title="${2:-}"
types='feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert'
pattern="^($types)(\([a-z0-9._/-]+\))?!?: [^ ].{0,99}$"
fail=0
check() {
  if printf '%s\n' "$1" | grep -Eq "$pattern"; then printf 'pass  %s\n' "$1"
  else printf 'FAIL  %s\n' "$1"; fail=1; fi
}
[ -n "$title" ] && check "$title"
git log --no-merges --format=%s "$base..HEAD" > /tmp/subjects.$$
while IFS= read -r subject; do check "$subject"; done < /tmp/subjects.$$
rm -f /tmp/subjects.$$
[ "$fail" -eq 0 ] || printf '\nUse: <type>(<scope>)?: <summary>  with type one of %s\n' "$types"
exit "$fail"
