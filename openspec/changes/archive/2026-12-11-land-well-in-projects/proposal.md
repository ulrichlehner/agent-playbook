## Why

A review on 2026-12-11 checked three adopting projects at 0.48.0. Each one carried two "Needs you" lines that were false: "Run the playbook installer once by hand to update the skipped workflow files" and "In Codex, run /hooks once". The installer wrote them during the bot's update, and nothing removed them. Session start took 17.6 seconds in a fresh clone, greeted like a first session there, and lost its update lines in sessions that refuse GraphQL. The user agreed to the fixes in chat on the same day.

## What Changes

- **No false reminders:** the installer writes no step that the agent does itself, and the Codex step only where Codex is in use. `UPDATING.md` removes the old lines.
- **State in the lock:** "news said" and "steps open after an update" are lines in `.agents/playbook.lock`. The first-session greeting and the `.git` markers for both are gone.
- **REST only:** session start reads open PRs through REST. `threads.sh` replies through REST and resolves through GraphQL only where it can. A check fails on `gh pr`, `gh issue`, `gh repo` or `gh run` in kit scripts.
- **Side by side:** session start runs its lookups at once: 5.9 seconds in a fresh clone (was 17.6), 1.6 seconds with warm caches (was 4.1).
- **Stale status file:** flagged also after a week with at least one commit. The agent that finishes an update PR refreshes it.
- **The playbook repo:** no update offer to itself.

## Impact

- Specs: `installer` (reminders, lock state), `communication` (session start).
- Kit: `session-start.sh`, `playbook-version.sh`, `playbook-check.sh`, `threads.sh`, `install.sh`, two skill sentences, `UPDATING.md`.
- Footprint: the session-start text shrinks.
- Projects: one step in `UPDATING.md` (remove the two lines).
