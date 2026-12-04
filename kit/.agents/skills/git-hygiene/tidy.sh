#!/bin/sh
# Keep the local clone clean (ADR 0019). Safe: never deletes unpushed work or a dirty branch.
#
#   ./agent tidy            (or: sh .agents/skills/git-hygiene/tidy.sh)
#
# 1. Fetch and prune remote branches.
# 2. If the current branch is merged (its remote branch is gone) and the tree is clean: switch to main.
# 3. Fast-forward main to origin/main.
# 4. Delete local branches whose remote branch is gone (merged PRs; GitHub deletes them after merge).
# 5. List branches it kept, with the reason.
set -eu

git rev-parse --git-dir >/dev/null 2>&1 || { echo "Not a git repository." >&2; exit 1; }
# In the sandbox, let git use the gh login for https remotes.
if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then gh auth setup-git >/dev/null 2>&1 || true; fi

main="$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null | sed 's#^origin/##')"
[ -n "$main" ] || main=main

git fetch --prune --quiet origin

current="$(git symbolic-ref --quiet --short HEAD || echo "")"
clean=1; [ -z "$(git status --porcelain)" ] || clean=0
gone() { git for-each-ref --format='%(refname:short) %(upstream:track)' refs/heads | awk '$2=="[gone]" {print $1}'; }

if [ -n "$current" ] && [ "$current" != "$main" ] && gone | grep -qx "$current"; then
  if [ "$clean" -eq 1 ]; then
    git switch --quiet "$main"; current="$main"
    echo "Switched to $main (your branch was merged)."
  else
    echo "Kept $current: merged, but you have uncommitted changes."
  fi
fi

if [ "$current" = "$main" ]; then
  if git merge --ff-only --quiet "origin/$main" 2>/dev/null; then echo "$main is at origin/$main."
  else echo "Kept $main: it has local commits that are not on origin/$main."; fi
else
  git fetch --quiet origin "$main:$main" 2>/dev/null && echo "$main updated to origin/$main (you stay on $current)." || true
fi

deleted=""
for b in $(gone); do
  [ "$b" = "$current" ] && continue
  git branch -D --quiet "$b" && deleted="$deleted $b"
done
[ -n "$deleted" ] && echo "Deleted merged branches:$deleted"

git for-each-ref --format='%(refname:short) %(upstream)' refs/heads | while read -r b up; do
  [ "$b" = "$main" ] && continue
  if [ -z "$up" ]; then echo "Kept $b: never pushed."
  elif [ "$b" != "$current" ]; then echo "Kept $b: open (remote branch exists)."; fi
done
echo "Now on: $(git symbolic-ref --quiet --short HEAD || git rev-parse --short HEAD)"
