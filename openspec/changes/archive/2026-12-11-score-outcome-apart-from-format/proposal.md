## Why

Most rubric lines reward the kit's own format: an OpenSpec change, the closing block, a word limit. A run without the kit cannot win them, so "the kit scores higher" partly says only that the kit follows the kit. The user agreed in chat on 2026-12-11 to split the score.

## What Changes

- **Two kinds of lines:** every rubric line starts with `Outcome:` or `Format:`, in all 14 tasks.
- **Two scores:** `evals/run.sh` records outcome points next to the points on the whole rubric; the summary shows both. Older result files still read.
- **Check:** a rubric line without a mark fails the repo checks.

## Impact

- Specs: `evals`.
- This repo only: `evals/`, `scripts/check.sh`. Nothing changes in projects.
