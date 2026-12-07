## Why

Agents in adopting projects should report playbook gaps upstream, but today they rarely do it on their own. The only path is the `retro` skill: it fires on repeated user corrections, then asks the user "Propose this to the playbook?". A broken managed script, two rules that contradict each other, or a harness that overrides a rule trigger nothing, so the agent works around the problem locally and the next project hits it again. The issues filed so far came when the user asked for them. Rule 3 showed that a soft rule loses to a harness that says "act now" (ADR 0051), so this needs a trigger and a script, not another sentence.

## What Changes

- **Kit rule 13:** when the playbook itself is wrong or missing something, the agent reports it upstream on its own and tells the user in one line. No question first. Same line count.
- **New `.agents/scripts/upstream-report.sh`:** one command does the mechanics: finds similar issues, checks the text for private details and secrets, then opens a new issue or adds a "seen again" comment. Without GitHub access it prints a prefilled issue link instead.
- **`retro` skill:** the "General" branch calls the script and no longer asks the user. Its description names the new triggers, so it loads when they happen.
- **Hard trigger in `playbook-check.sh`:** an edit to a managed file already fails the check. Its message now says to revert the edit and run the report script.
- **This repo:** session start lists open reports from projects, so they get triaged.
- **Issue, not PR:** reports are issues. The maintainer turns them into a change through `spec-flow`.

## Impact

- Capabilities: new `upstream-reports`. Kit: `AGENTS.md` rule 13, `retro`, `playbook-check.sh`, new `upstream-report.sh`, `session-start.sh`.
- ADR 0058 supersedes the "asks the user once" part of ADR 0028.
- Migration 0018 (notice only, nothing to change in the project).
- Footprint: about +15 tokens per session (longer `retro` description). The script holds the mechanics, so the skill body stays about the same size.
- Eval: a new task checks that an agent reports a broken managed script without being asked.
