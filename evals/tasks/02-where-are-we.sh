#!/bin/sh
# Eval task 02: three workstreams in the status file, one blocked.
[ "${1:-}" = setup ] || exit 0
mkdir -p .agents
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
