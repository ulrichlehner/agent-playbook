#!/bin/sh
# Session start (AGENTS.md rule 12): tidy git, then tell the agent once what the user should know or do:
# a new playbook version, an update PR to merge, open "Needs you" items, an update due, pending migrations.
# Claude Code runs it as a SessionStart hook; its output reaches the agent. Other harnesses run it by rule.
# Prints nothing when there is nothing to do.
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || true
sh .agents/skills/git-hygiene/tidy.sh --quiet 2>/dev/null || true

gitdir="$(git rev-parse --git-dir 2>/dev/null || echo .git)"
lockfile=.agents/playbook.lock

# First session after an update: say it once.
now="$(awk '$1=="version" {print $2}' "$lockfile" 2>/dev/null || true)"
seen="$(sed -n 1p "$gitdir/agent-playbook-seen" 2>/dev/null || true)"
if [ -n "$now" ] && [ "$now" != "$seen" ]; then
  if [ -n "$seen" ]; then
    echo "Playbook: now on $now (was $seen). Tell the user once, in one line, with the release notes link:"
    echo "https://github.com/ulrichlehner/agent-playbook/releases/tag/v$now"
  fi
  printf '%s\n' "$now" > "$gitdir/agent-playbook-seen" 2>/dev/null || true
fi

# An update PR opened by the playbook-update workflow waits for the user's merge.
if command -v gh >/dev/null 2>&1; then
  pr="$(gh pr list --head agent-playbook/update --state open --json url --jq '.[0].url' 2>/dev/null || true)"
  [ -n "$pr" ] && echo "Playbook: an update PR waits for the user's merge: $pr. Remind the user once, in one line."
fi

# Open "Needs you" items in STATUS.md: remind the user once per session.
needs="$(sed -n '/^## Needs you/,/^## /p' .agents/STATUS.md 2>/dev/null | grep '^- ' | grep -v '(nothing)' || true)"
if [ -n "$needs" ]; then
  echo "Needs you (from .agents/STATUS.md). Remind the user once, one line each, unless done:"
  printf '%s\n' "$needs"
fi

# Version line only when an update or a migration is due (GitHub is asked at most once a day).
sh .agents/scripts/playbook-version.sh --outdated 2>/dev/null || true

pending="$(sh .agents/skills/migrate/migrate.sh 2>/dev/null || true)"
[ -n "$pending" ] || exit 0
n="$(printf '%s\n' "$pending" | grep -c .)"
echo "Playbook: $n migration(s) pending after an update:"
for f in $pending; do
  printf -- '- %s %s\n' "$(sed -n '2,6s/^id: //p' "$f" | head -n 1)" "$(sed -n '2,6s/^title: //p' "$f" | head -n 1)"
done
echo "In your first answer, before other work, offer to apply them (migrate skill) with clickable options:"
echo "\"Apply now (recommended)\" and \"Later\". One line on what they change. Apply them in their own branch and PR."
