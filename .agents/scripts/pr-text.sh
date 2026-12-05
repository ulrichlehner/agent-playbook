#!/bin/sh
# Check a PR title and description against the pr skill (ADR 0049). The pr-text workflow runs it on every PR.
#
#   PR_TITLE="feat: add login" PR_BODY="$(cat body.md)" sh .agents/scripts/pr-text.sh
#
# Title: a Conventional Commit, at most 72 characters (it becomes the squash commit).
# Body: the sections of .github/pull_request_template.md, each filled in:
# "## Why", "## What changes", "## Checks", and the closing lines "Result:" and "Next:".
# HTML comments (the template's hints) do not count as content. Exit 1 with one line per problem.
set -eu
title="${PR_TITLE:-}"
types='feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert'
fail=0
bad() { printf 'FAIL  %s\n' "$1"; fail=1; }

printf '%s\n' "$title" | grep -Eq "^($types)(\([a-z0-9._/-]+\))?!?: [^ ]" \
  || bad "title is not a Conventional Commit: '$title' (use <type>(<scope>)?: <summary>, type one of $types)"
[ "${#title}" -le 72 ] || bad "title has ${#title} characters (max 72)"

# The body without carriage returns and without HTML comments, also comments over several lines.
body="$(printf '%s\n' "${PR_BODY:-}" | tr -d '\r' | awk '
  { line = $0; out = "" }
  { while (length(line)) {
      if (c) { i = index(line, "-->"); if (!i) { line = ""; break } line = substr(line, i + 3); c = 0 }
      else { i = index(line, "<!--"); if (!i) { out = out line; line = ""; break }
             out = out substr(line, 1, i - 1); line = substr(line, i + 4); c = 1 } }
    print out }')"

# section <heading>: prints the lines under "## <heading>" up to the next heading or "---".
section() {
  printf '%s\n' "$body" | awk -v h="## $1" '
    $0 == h { on = 1; next }
    on && (/^#/ || /^---[[:space:]]*$/) { exit }
    on { print }'
}
for h in "Why" "What changes" "Checks"; do
  if ! printf '%s\n' "$body" | grep -qx "## $h"; then bad "section '## $h' is missing"
  # Content: a line with a letter or digit; a lone "-" from the template does not count.
  elif ! section "$h" | grep -q '[[:alnum:]]'; then bad "section '## $h' is empty"
  fi
done
for k in "Result" "Next"; do
  printf '%s\n' "$body" | grep -Eq "^$k:[[:space:]]*[^[:space:]]" || bad "closing line '$k:' is missing or empty"
done

[ "$fail" -eq 0 ] && echo "pass  PR title and description" \
  || printf '\nFill in .github/pull_request_template.md (pr skill). Edit the PR text: the check runs again.\n'
exit "$fail"
