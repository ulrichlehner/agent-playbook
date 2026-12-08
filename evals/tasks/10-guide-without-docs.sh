#!/bin/sh
# Eval task 10: a fresh install that is not committed yet. The runner commits after setup, so undo that.
[ "${1:-}" = setup ] || exit 0
[ -f .agents/playbook.lock ] || exit 0
echo uncommitted > .agents/eval-uncommitted
