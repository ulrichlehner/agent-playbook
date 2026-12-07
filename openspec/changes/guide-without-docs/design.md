## Context

The user's rule: they never learn the tooling or read a manual; the playbook guides them proactively. ADR 0027 covers automation and hiding internals. ADR 0040 covers reminders until done. ADR 0048 covers interactive commands. What is missing is the positive duty: the agent brings the guidance to the user, with the reason, at the right moment, and no path depends on the user having read something.

## Decisions

### One sentence in rule 1, details in the skill

The rule is always loaded, so it gets one sentence. Wording: "The user never needs docs or commands: guide them unasked, when a step matters, with what to do and why." The how (what, why now, what you will see; no doc links as a substitute) lives in `communicate`, which loads on nearly every reply. Rule 1 drops "report outcomes" (the closing block already does it) so the block stays at or under 900 tokens after PR 180.

### Prefer a check over a sentence

`reply-check.sh` gets one pattern list for "send the user to read" phrases. It is a heuristic, so it warns on drafts the agent checks; it does not gate CI.

### Every user step lands in STATUS.md

Session start already reminds "Needs you" items from `.agents/STATUS.md` every session. So the installer, the one place that prints user steps outside an agent, appends its items there (deduplicated, `(nothing)` removed). The item for `github-setup` is left to PR 177's drift check, so the two do not remind twice.

### First session greets

Session start already keeps `agent-playbook-seen` in the git dir. When it is missing, this is the first session in this clone: it prints one instruction to open with what the playbook does for the user and their next step, in up to three lines. A fresh clone of an adopted repo gets it once too, which suits a new team member.

### README stays a reference, not a manual

The README is for people deciding whether to adopt. It keeps the command table, but says the user never needs it. No other doc changes: they are references for the curious, never a step in a flow.

## Risks

- **Over-guiding:** more unasked messages. The `communicate` limits (max 3 items, one line each) still apply; guidance rides in the closing block.
- **False positives in `reply-check.sh`:** phrases like "see the PR" are fine. The list targets docs, README, manual, `--help` and release notes only.
