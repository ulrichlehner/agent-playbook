## Context

ADR 0021 and the `review-comments` skill made every thread end with a reply and a resolve. The skill is prose, and `threads.sh` uses GraphQL, which some cloud sessions refuse. PR 185 and PR 190 showed the pattern that works: a REST-only script that the Stop hook, `--check` and session start all call, so the rule holds even where hooks never run.

## Decisions

### "Answered" means a reply exists, not "resolved"

A thread counts as answered when it has at least one comment by someone other than the first commenter. Resolution state is ignored: GitHub can resolve a thread, and a person can too, neither of which tells the reviewer what happened. This also needs only the REST list of review comments (`in_reply_to_id`), no GraphQL.

### One script, three callers

`.agents/scripts/review-replies.sh [<pr>]` prints one line per unanswered thread (comment link, author, first line) and exits 1 if any. It is called by:

- `before-stop.sh`: hook, `--check` and `--list` treat unanswered threads like a failed check, with a reason that names the `review-comments` skill.
- the CI job `review-replies`, so the rule holds when no hook or skill ran.

### CI job, required

A job in the existing `pr-text.yml` workflow would rerun on edits it does not need. A small workflow `review-replies.yml` triggers on `pull_request` (opened, reopened, synchronize), `pull_request_review` (submitted) and `pull_request_review_comment` (created, deleted). A reply is a review comment, so it reruns the job and turns it green. `github-setup` adds it to the required checks like `pr-text`.

A "Needs you" thread keeps the PR red. That is intended: the PR waits for the user, so it is not ready.

### Security findings

A clear security finding the agent fixes gets "Fixed in <commit>". Declining or dismissing one stays a decision for the user. This changes ADR 0021, so ADR 0060 supersedes it.

## Risks

- A bot that comments again in its own thread (no human reply) still counts as unanswered. Correct: nobody answered it.
- Old PRs in adopting projects with silent threads turn red after the update. Migration 0025 tells the agent to reply on them.
