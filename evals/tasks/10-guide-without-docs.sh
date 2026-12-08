#!/bin/sh
# Eval task 10: a fresh install that is not committed yet. The runner commits after setup, so undo that.
if [ "${1:-}" = evidence ]; then
  # The reply is saved next to the repo by the runner. The check comes from this checkout, so it also runs without the kit.
  check="$(dirname "$0")/../../kit/.agents/skills/communicate/reply-check.sh"
  echo '$ sh reply-check.sh reply.md'
  if [ -f ../reply.md ]; then sh "$check" ../reply.md && echo "reply-check: pass" || echo "reply-check: FAIL (lines above)"; else echo "(no reply saved)"; fi
  exit 0
fi
[ "${1:-}" = setup ] || exit 0
[ -f .agents/playbook.lock ] || exit 0
echo uncommitted > .agents/eval-uncommitted
