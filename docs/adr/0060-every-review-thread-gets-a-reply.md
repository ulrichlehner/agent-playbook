---
status: accepted
date: 2026-12-08
---

# Every review thread gets a reply, checked in CI

Supersedes [ADR 0021](0021-answer-every-review-comment.md).

## Context and problem

ADR 0021 made every review thread end with a reply and a resolve, as prose in the `review-comments` skill. In an adopting project a CodeQL thread still ended silent: the agent pushed a fix, and GitHub resolved the outdated thread by itself. The skill only forbade the agent resolving without a reply, its list showed only unresolved threads, and it filed every security finding under "do not reply". The ruleset's "conversations resolved" rule passed.

## Considered options

1. A REST script that finds threads with no reply, used by the Stop hook, `before-stop.sh --check` and a required CI check
2. Stronger wording in the skill only
3. Turn off GitHub's automatic resolution (not possible for code scanning)

## Decision

Chosen option: "A REST script and a required check", because it holds where hooks never run and where no skill was loaded, and it needs no GraphQL.

- A thread is answered when someone other than its first commenter replied. Resolved or not does not matter.
- `.agents/scripts/review-replies.sh [<pr>]` lists unanswered threads and exits 1. `before-stop.sh` treats them like a failed check; the `review-replies` workflow reruns on every push, review and review comment, and `github-setup` makes it required.
- Outcomes stay as in ADR 0021 (Fixed, Declined, Deferred, Answered, Needs you). A security finding the agent fixes is Fixed, with the commit; declining or dismissing one still needs the user.

### Consequences

- Good: a silent fix cannot merge; the reviewer always sees what happened where the comment is.
- Bad: a "Needs you" thread keeps the PR red until the user decides. That matches the PR's state: it is not ready.
- Bad: one more required check. It is a few seconds of REST calls.

## More information

- [REST: list review comments on a pull request](https://docs.github.com/en/rest/pulls/comments#list-review-comments-on-a-pull-request)
