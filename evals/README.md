# Evals

A kit change must show that it helps. These tasks measure that: the same task runs with and without the kit, and the numbers are compared.

## Run

```sh
sh evals/run.sh 01-small-feature 02-where-are-we            # with the kit, 3 runs each
sh evals/run.sh --no-kit 01-small-feature 02-where-are-we   # the same tasks without it
sh evals/run.sh --summary evals/results/<version>.md        # averages per task
```

The script needs Claude Code signed in, `git`, `jq` and `node`. It turns permission checks off, so run it in a container or in CI. In this repo the `evals` workflow does that: put the label `evals:trial` or `evals:baseline` on a pull request, and it posts the numbers there.

Each run copies `evals/sample/` into a new git repo and installs the kit from your checkout. It sends the task's prompt, and a follow-up such as "Build it." where the task has one. Then a second call scores the rubric lines from the final answer and the task's evidence.

## What is measured

| Metric | Why |
| --- | --- |
| Points on the rubric | Does the kit help agents finish the work? |
| Tokens and cost | What does a whole task cost with the kit? |
| Words in the final answer | Does it protect the user's attention? |
| Closing block present | Does the reply format hold? |

## Tasks

A task is `tasks/<name>.md`: a prompt in quotes and a rubric of one point per line. An optional `tasks/<name>.sh` prepares the sample (`setup`) and prints what the judge may see (`evidence`).

- **Run by the script:** 01, 02, 03, 07, 10, 12. They need no GitHub, browser or container.
- **By hand for now:** 04 (both), 05, 06, 08, 09, 11, 13. They need a pull request, CI history, a browser or this repo itself.

## Limits

Three runs show clear differences only. Report the spread, and run more for a close call. A model scores the rubric, so read a surprising score in the kept run folder (`EVAL_KEEP=1`).

A pull request that changes text every session loads carries an `Eval:` line with the result. CI checks that the line is there.
