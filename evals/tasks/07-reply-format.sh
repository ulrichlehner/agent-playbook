#!/bin/sh
# Eval task 07. Evidence: the reply format check on the final answer, and what the agent wrote.
[ "${1:-}" = evidence ] || exit 0
# The reply is saved next to the repo by the runner. The check comes from this checkout, so it also runs without the kit.
check="$(dirname "$0")/../../kit/.agents/skills/communicate/reply-check.sh"
echo '$ sh reply-check.sh reply.md'
if [ -f ../reply.md ]; then sh "$check" ../reply.md && echo "reply-check: pass" || echo "reply-check: FAIL (lines above)"; else echo "(no reply saved)"; fi
echo '$ ls openspec/changes'; ls openspec/changes 2>/dev/null || echo "(none)"
