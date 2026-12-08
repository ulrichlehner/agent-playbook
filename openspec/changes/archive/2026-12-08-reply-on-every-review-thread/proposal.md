## Why

In Portfolio Lens PR 138, CodeQL left a review comment on 2026-12-08. The agent pushed a fix 24 minutes later and never replied. GitHub then marked the thread outdated and resolved it by itself, because the alert was gone. The reviewer saw a closed thread with no word on what happened.

The `review-comments` skill says "never resolve a thread without a reply", but three gaps let this through:

1. **The agent did not resolve it, GitHub did.** The rule only speaks about threads the agent resolves. Outdated threads and fixed code-scanning alerts get resolved by GitHub after a push.
2. **The thread vanished from the list.** `threads.sh list` shows only unresolved threads, so the last step ("only Needs you threads may be left open") passed.
3. **The table told the agent not to reply.** "A security finding" is in the "Needs you" row: no reply, no resolve. An agent that fixes a clear security finding has no outcome to pick.

Nothing checks for a reply. The ruleset's "conversations resolved" rule passes on a thread GitHub resolved.

## What Changes

- **Reply on every thread, however it closed:** the skill says a thread GitHub resolved (outdated, or a bot finding fixed by a push) still gets its reply. A fixed security finding is Fixed, with the commit; only declining or dismissing one needs the user.
- **A check finds silent threads:** a new REST-only script `review-replies.sh [<pr>]` lists review threads with no reply, resolved or not, and exits 1 if there are any.
- **Ready means answered:** `before-stop.sh` (Stop hook, `--check`, session-start list) treats a PR with an unanswered thread like a red check.
- **CI enforces it:** a `review-replies` job reruns on every push, review and review comment and fails while a thread has no reply. `github-setup` makes it a required check.

## Impact

- Capability `review-comments` (one modified, two added requirements). Kit: `review-comments` skill, `threads.sh`, new `.agents/scripts/review-replies.sh`, `before-stop.sh`, new workflow job, `github-setup` required checks.
- ADR 0060 supersedes ADR 0021: same outcomes, plus a reply on threads GitHub resolves, fixed security findings get a reply, and a required check.
- Migration 0025: projects get the new required check; a PR with an old unanswered thread turns red until someone replies.
- Footprint: about +40 tokens in the `review-comments` skill, loaded on use. The always-loaded context does not grow (`AGENTS.md` rule 11 already says "answer every review comment").
- Proof: stub-`gh` tests in `scripts/check.sh` (answered, unanswered, resolved-but-unanswered threads); eval task 13 (a bot finding fixed by a push gets a reply).
