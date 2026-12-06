## Why

An agent replied on a review thread ("raised with the owner") and left it open. The skill had separate reply and resolve steps, and no outcome for "answered, but the user may still decide". The reviewer saw an answered thread that looked unhandled.

## What Changes

- `threads.sh done <comment-id> <text>` replies and resolves in one step; the skill uses it for every handled thread.
- The skill says a reply closes the thread: a thread for the user gets no reply; otherwise decline or defer, resolve, and tell the user.
- Before the report, `threads.sh list` must show only "Needs you" threads.

## Impact

- Capability: `review-comments` (new). Kit: `review-comments` skill and `threads.sh`.
- Migration: none. The skill is a managed file the update replaces; open threads need no change.
