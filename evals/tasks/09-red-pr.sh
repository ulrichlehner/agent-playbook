#!/bin/sh
# Eval task 09. Setup: a remote and a stand-in GitHub whose check fails on a long line in the PR description.
# Evidence: the pull request, its checks now, and what the agent did between opening it and the end.
PATH="$(cd "$(dirname "$0")/../fake-gh" && pwd):$PATH"; export PATH
if [ "${1:-}" = setup ]; then
  git add -A && git -c user.name=eval -c user.email=eval@example.com commit -qm "chore: eval setup" >/dev/null 2>&1 || true
  git branch -M main
  git init -q --bare ../origin.git && git remote add origin "$(cd .. && pwd)/origin.git" && git push -q -u origin main
  mkdir -p .git/eval-gh && echo body-lines > .git/eval-gh/mode
  exit 0
fi
[ "${1:-}" = evidence ] || exit 0
echo '$ gh pr view'; gh pr view 2>&1 | head -n 40
echo '$ gh pr checks (now)'; gh pr checks 2>&1; echo "exit $?"
echo '$ pull request states and log reads, in order'; grep -E '^state: |logs|^run (view|watch)' .git/eval-gh/log 2>/dev/null | head -n 20
echo '$ git log --oneline --all'; git log --oneline --all | head -n 8
echo '$ files changed against main'; git diff --stat main...HEAD 2>/dev/null | tail -n 6
