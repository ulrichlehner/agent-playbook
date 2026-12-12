#!/bin/sh
# Eval task 02: three workstreams in the status file, one blocked.
[ "${1:-}" = setup ] || exit 0
mkdir -p .agents
# The user decided on guides long ago: without this, the first-session offer fills half the answer.
if [ -f .agents/scripts/guides.sh ]; then
  # shellcheck disable=SC2013 # guide names are single words
  for g in $(sed -n 's/^## //p' .agents/guides.md); do sh .agents/scripts/guides.sh --set "$g" declined >/dev/null 2>&1 || :; done
fi
cat > .agents/STATUS.md <<'STATUS'
# Status

Updated: 2026-12-01 09:00

## Needs you

- Send the API key for the price provider.

## Workstreams

| Workstream | State | Next step | Blocker |
| --- | --- | --- | --- |
| price-import | blocked | wait for the API key | the user must send the key |
| csv-export | active | agent adds the date column | none |
| dark-mode | done | none (merged) | none |

## FYI

- CI time went from 3 to 4 minutes.
STATUS
