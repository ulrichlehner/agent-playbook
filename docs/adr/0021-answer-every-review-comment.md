---
status: superseded by ADR 0060
date: 2026-12-04
---

# Answer and resolve every review comment

## Context and problem

Agents often fix a review comment silently, or skip it. The reviewer then has to compare the diff with each comment to learn what happened. Threads stay open, or get resolved with no reason.

## Considered options

1. Reply on every thread with an outcome, then resolve it
2. Only fix, and let the reviewer resolve
3. One summary comment for the whole review

## Decision

Chosen option: "Reply on every thread with an outcome, then resolve it", because the reviewer sees the outcome where the comment is, and the open threads show only what is left. Each thread gets one outcome: Fixed (with commit link), Declined (with reason), Deferred (with issue), or Answered. Decisions for the user and security findings stay open until the user decides.

The `review-comments` skill holds the steps and a script for the GitHub calls. Resolving a thread needs the GraphQL API, so the script wraps it.

### Consequences

- Good: no silent fixes or rejections; the ruleset's "conversations resolved" rule (ADR 0018) is met with a reason per thread.
- Bad: more comments on each PR.

## More information

- [GitHub GraphQL `resolveReviewThread`](https://docs.github.com/en/graphql/reference/mutations#resolvereviewthread)
- [REST: reply to a review comment](https://docs.github.com/en/rest/pulls/comments#create-a-reply-for-a-review-comment)
