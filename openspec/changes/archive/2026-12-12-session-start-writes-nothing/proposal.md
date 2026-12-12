## Why

Eval runs on 2026-12-11 and 2026-12-12 (`evals/results/0.49.0-eval-findings.md`) showed two flaws that wording did not fix. Session start wrote "said" marks into `.agents/playbook.lock`, so every first task had a changed file nobody asked for: agents committed it with their change, and 2 of 12 replies talked about it. And 7 of 12 replies ended without the `---` line or the `- **Next:**` line: agents that did not load the `communicate` skill knew only that a "closing block" exists, not its form. The user asked for both to be fixed at the cause.

## What Changes

- **Session start writes nothing:** it changes no tracked file. What a clone already heard (the new version, the guide offer) is a file in `.git`.
- **The installer records the offer:** it marks undecided guides as offered and writes `offer-until <time>`, 7 days ahead, into the lock, as part of the install or update commit. Session start offers them once per clone until then. `guides.sh --set <name> open` starts a new week.
- **News has an age:** a new release is named once per clone in its first 7 days, and only while no update PR is open. The `news` lock line and `playbook-version.sh --news-said` are gone.
- **Kept guides:** only the installer adopts a guide the project already meets.
- **The closing block's form is always in view:** rule 2 of the playbook block shows the `---` line and the two list lines.
- **Eval task 03:** its setup adopts the `testing` guide, whose rule (test first for a bug) the rubric scores.

## Impact

- Specs: `installer` (lock state), `guides` (offer, news), `communication` (closing block).
- Kit: `session-start.sh`, `guides.sh`, `playbook-version.sh`, `install.sh`, `AGENTS.md` rule 2, `guides` skill.
- Footprint: the playbook block grows by 13 tokens; the session-start text shrinks.
- Projects: no step. An old `news` line leaves the lock with the next update.
