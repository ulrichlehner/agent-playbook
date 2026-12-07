#!/bin/sh
# Stop hook, wired in .claude/settings.json and .codex/hooks.json.
#
# When the agent is about to end its turn and the branch's open PR has a failed or
# running check, it keeps the agent working: "Ready means green" (pr skill) as a
# sentence lost to the harness's "done" default. It blocks once per head commit
# and check state, so an agent that cannot fix a check is not held in a loop.
# Silent when green, with no PR, or without gh.
#
#   before-stop.sh          hook mode: reads the hook payload on stdin
#   before-stop.sh --list   one line per open PR whose newest run of a check failed (session start)

# Per check name only the newest run counts: a cancelled older run that failed does not.
checks='[.statusCheckRollup[] | {n: (.name // .context), s: (.conclusion // .state // ""), st: (.status // "COMPLETED"), t: (.startedAt // "")}]
  | group_by(.n) | map(max_by(.t))'
failed='.s == "FAILURE" or .s == "TIMED_OUT" or .s == "ERROR" or .s == "STARTUP_FAILURE"'

command -v gh >/dev/null 2>&1 || exit 0

if [ "${1:-}" = --list ]; then
  gh pr list --state open --limit 30 --json number,title,url,statusCheckRollup \
    --jq ".[] | select($checks | any($failed)) | \"- #\(.number) \(.title): \(.url)\"" 2>/dev/null | head -n 5
  exit 0
fi

input="$(cat)"
# Claude Code sets CLAUDE_PROJECT_DIR; Codex sends the session's cwd in the payload.
dir="${CLAUDE_PROJECT_DIR:-}"
[ -n "$dir" ] || dir="$(printf '%s' "$input" | tr '\n' ' ' | sed -n -E 's/.*"cwd": *"(([^"\\]|\\.)*)".*/\1/p')"
cd "${dir:-.}" 2>/dev/null || exit 0
git symbolic-ref -q HEAD >/dev/null 2>&1 || exit 0

# "<number> <head sha> green|pending|failed <names>"
state="$(gh pr view --json number,headRefOid,statusCheckRollup --jq "($checks) as \$c
  | (\$c | map(select($failed) | .n)) as \$f
  | (\$c | map(select(.st != \"COMPLETED\" or .s == \"PENDING\" or .s == \"EXPECTED\") | .n)) as \$p
  | \"\(.number) \(.headRefOid) \" + (if (\$f | length) > 0 then \"failed \" + (\$f | join(\", \"))
      elif (\$p | length) > 0 then \"pending \" + (\$p | join(\", \")) else \"green\" end)" 2>/dev/null)" || exit 0

# shellcheck disable=SC2086 # split the state into words
set -- $state
[ $# -ge 3 ] || exit 0
pr="$1"; kind="$3"; shift 3; names="$(printf '%s' "$*" | sed 's/["\\]//g')"
[ "$kind" = green ] && exit 0

# Once per state: a new push or a pending check that turns red blocks again.
memo="$(git rev-parse --git-dir 2>/dev/null)/agent-playbook-stop"
[ "$(cat "$memo" 2>/dev/null)" = "$state" ] && exit 0
printf '%s\n' "$state" > "$memo" 2>/dev/null || exit 0

if [ "$kind" = failed ]; then
  reason="PR #$pr has failed checks: $names. Before you report: find the cause (gh pr checks $pr, gh run view <run id> --log-failed), fix it and push. If your change did not cause it or it needs the user, say so in your reply."
else
  reason="PR #$pr has checks still running: $names. Wait for them (gh pr checks $pr --watch), then fix what fails before you report."
fi
printf '{"decision":"block","reason":"%s"}\n' "$reason"
exit 0
