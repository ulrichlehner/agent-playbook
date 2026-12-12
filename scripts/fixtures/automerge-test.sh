#!/bin/sh
# Runs the merge step of dependabot-automerge.yml against a stand-in gh (ADR 0036).
#
#   sh scripts/fixtures/automerge-test.sh <workflow file>
#
# Case 1: a private repo on a free plan, where the rules and branch APIs answer 403 with a JSON body on stdout.
# The step must not arm auto-merge: without required checks, gh merges at once, even with red CI.
# Case 2: the branch requires one check. The step must arm auto-merge. Exit 1 when either case fails.
set -eu
wf="${1:?usage: automerge-test.sh <workflow file>}"; d="$(mktemp -d)"; trap 'rm -rf "$d"' EXIT
awk '/^        run: \|/ {on=1; next} on && /^          / {sub(/^          /, ""); print; next} on {exit}' "$wf" > "$d/step.sh"
[ -s "$d/step.sh" ] || { echo "no run step found in $wf"; exit 1; }
stand_in() { # stand_in <answer of the rules API, or "403">
  if [ "$1" = 403 ]; then
    api='echo "{\"message\":\"Upgrade to GitHub Pro or make this repository public to enable this feature.\",\"status\":\"403\"}"; exit 1'
  else api="echo $1"; fi
  # shellcheck disable=SC2016 # $1 and $2 belong to the stand-in gh
  printf '#!/bin/sh\ncase "$1 $2" in\n  "pr merge") echo MERGE-ARMED ;;\n  "api "*) %s ;;\nesac\n' "$api" > "$d/gh"
  chmod +x "$d/gh"
}
run() { PATH="$d:$PATH" REPO=o/r BASE=main PR=https://example.invalid/pr/1 ECOSYSTEM=npm DEPS='[]' sh "$d/step.sh" 2>&1 || true; }
fail=""
stand_in 403; run | grep -q MERGE-ARMED && fail="$fail merged-when-the-API-refused"
stand_in 1; run | grep -q MERGE-ARMED || fail="$fail not-armed-with-a-required-check"
[ -z "$fail" ] || { echo "dependabot-automerge:$fail"; exit 1; }
