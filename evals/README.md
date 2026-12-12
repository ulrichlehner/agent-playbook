# Evals

A kit change must show that it helps. These tasks measure that: the same task runs with and without the kit, and the numbers are compared.

## Run

```sh
sh evals/run.sh 01-small-feature 02-where-are-we            # with the kit, 3 runs each
sh evals/run.sh --no-kit 01-small-feature 02-where-are-we   # the same tasks without it
sh evals/run.sh --summary evals/results/<version>.md        # averages per task
```

The script needs Claude Code signed in, `git`, `jq` and `node`. It turns permission checks off, so run it in the dev container: `./agent sh -c 'sh evals/run.sh ...'`. That is how evals run for now. The `evals` workflow can do the same in CI once the repository has the secret `CLAUDE_CODE_OAUTH_TOKEN`: a label `evals:trial` or `evals:baseline` on a pull request starts it, and it posts the numbers there. Its runs of one month stay under 20 USD; the repository variable `EVALS_MONTHLY_CAP_USD` changes that.

Each run copies `evals/sample/` into a new git repo and installs the kit from your checkout. It sends the task's prompt, and a follow-up such as "Build it." where the task has one. Then a second call scores the rubric lines from the final answer and the task's evidence.

## What is measured

| Metric | Why |
| --- | --- |
| Outcome points | Does the user get a better result, whatever the method? |
| Points on the whole rubric | Does the agent also work and report the way the kit asks? |
| Tokens and cost | What does a whole task cost with the kit? |
| Words in the final answer | Does it protect the user's attention? |
| Closing block present | Does the reply format hold? |

## Tasks

A task is `tasks/<name>.md`: a prompt in quotes and a rubric of one point per line. Each line starts with `Outcome:` or `Format:`. An outcome line holds for any good agent: the feature works, a test covers it, the checks are named. A format line is the kit's own way: an OpenSpec change, the closing block, a word limit. A run without the kit can win outcome points, so only a gain there shows that the kit helps. Format points show that its rules are followed. An optional `tasks/<name>.sh` prepares the sample (`setup`) and prints what the judge may see (`evidence`).

- **Run by the script:** 01, 02, 03, 07, 09, 10, 12, 13. They need no GitHub, browser or container. Tasks 09 and 13 work on a pull request: `fake-gh/gh` stands in for the GitHub CLI, with one pull request, its checks and its review comments, and `git push` goes to a local repo.
- **By hand for now:** 04 (both), 05, 06, 08, 11. They need CI history, a browser or this repo itself.

## Limits

Three runs show clear differences only. Report the spread, and run more for a close call. A model scores the rubric, so read a surprising score in the kept run folder (`EVAL_KEEP=1`).

A pull request that changes text every session loads carries an `Eval:` line with the result. CI checks that the line is there and that the run is proven: a results file in the PR, or a link to the run or its comment. `Eval: none - <reason>` is for a change that cannot alter what an agent does.

## Baseline at 0.47.0

36 runs on the `sonnet` model: six tasks, three times, with and without the kit (`results/0.47.0.md`). The table has points on the whole rubric; these runs have no outcome column. They cost 7.57 USD and took 18 minutes.

| Task | Points with the kit | Without | Cost per run with the kit | Without |
| --- | --- | --- | --- | --- |
| 01 small feature | 4.7 of 5 | 1.3 | 0.51 | 0.17 |
| 02 where are we | 1.7 of 4 | 1.0 | 0.13 | 0.10 |
| 03 bug fix | 2.3 of 5 | 1.0 | 0.42 | 0.20 |
| 07 reply format | 1.7 of 5 | 1.7 | 0.25 | 0.10 |
| 10 guide without docs | 3.0 of 4 | 2.0 | 0.11 | 0.06 |
| 12 port plan | 3.7 of 5 | 1.0 | 0.28 | 0.18 |

What the numbers show:

- **Spec before code, proof and the port rule earn their place.** Tasks 01, 03 and 12 gain 1.3 to 3.4 points.
- **The closing block holds.** 16 of 18 kit runs end with it, and no run without the kit does.
- **The kit costs 2 to 4 times the tokens.** Nothing here shows a saving from sub-agents.
- **The status answer is too long.** Task 02 fails its 80-word line in every kit run. Part of that was the guide offer of a first session, which the task setup now removes.
- **The reply format shows no gain.** Task 07 scores the same with and without the kit, though answers shrink from 480 to 140 words. The task has no setup script yet, so its rubric is partly out of reach.
- **Two kit runs ended with no real answer** (03 run 1, 07 run 2), after 10 or more turns.

Tasks 07 and 10 ran without evidence scripts in this baseline, and task 10 had a rubric line for Codex hooks that a Claude Code run cannot meet. Both are fixed since; their baseline points are rough.

## Without rule 14

Rule 14 told the agent to give work to cheaper sub-agents. Nine runs of the kit without it (`results/0.47.0-no-rule-14.md`), against the baseline with it:

| Task | Points with rule 14 | Without | Cost per run with | Without |
| --- | --- | --- | --- | --- |
| 01 small feature | 4.7 | 5.0 | 0.51 | 0.52 |
| 03 bug fix | 2.3 | 2.0 | 0.42 | 0.55 |
| 12 port plan | 3.7 | 4.0 | 0.28 | 0.31 |

Points hold. Cost is the same on two tasks and higher on the bug fix, which is within the spread of three runs. So the rule left the rule block, and no tip replaced it: one task is not proof of a saving.

## Tasks 02, 07 and 10 again

After the fixes to these three tasks, 18 runs (`results/0.47.0-rerun-02-07-10.md`), kit without rule 14:

| Task | Points with the kit | Without | Words with the kit | Without |
| --- | --- | --- | --- | --- |
| 02 where are we | 1.7 of 4 | 1.0 | 120 | 194 |
| 07 reply format | 2.0 of 5 | 2.3 | 223 | 469 |
| 10 guide without docs | 2.3 of 3 | 1.3 | 138 | 7 |

- **Plan replies break the kit's own format.** In task 07 every kit run fails `reply-check.sh`: nested lists, more than 150 words, no step line first. The kit halves the words and gains no points.
- **The status answer is still too long.** 105 to 129 words against a limit of 80. A first-session sentence about the playbook now opens the answer, before the blocked item.
- **Guiding without docs works.** The kit gains a point in task 10.

The first two are open issues (223 and 224 in this repository), not new rules: a fix must show a gain on these tasks.

## After the fixes for issues 223 and 224

The `status` and `spec-flow` skills got sharper text for these two answers; no always-loaded text changed. Six runs (`results/0.48.0-fix-223-224.md`):

| Task | Points before | After | Words before | After |
| --- | --- | --- | --- | --- |
| 02 where are we | 1.7 of 4 | 4.0 | 120 | 48 |
| 07 reply format | 2.0 of 5 | 3.0 | 223 | 172 |

Task 02 passes in every run. In task 07 two of three replies now pass `reply-check.sh`. No reply starts with the step line: in a first session, a sentence about the playbook comes first. That part of issue 223 stays open.

## Step line first

One more sentence in `spec-flow`: nothing comes before the step line, also in a first session. Three runs of task 07 (`results/0.48.0-fix-223-step-line.md`): 4.3 of 5 points, up from 3.0. Every reply starts with the step line and passes `reply-check.sh`. Issue 223 is closed.

## Small changes and ports

Twelve runs on `claude-sonnet-5-5` (`results/0.49.0-small-change.md`): a small change is built at once, and a port still starts with a plan.

| Task | Points with the kit | Without | Outcome with the kit | Without | Tokens with the kit | Without |
| --- | --- | --- | --- | --- | --- | --- |
| 01 small change | 3.7 of 5 | 1.0 | 2.0 of 2 | 0.0 | 114k | 84k |
| 12 port plan | 3.7 of 5 | 0.7 | 2.7 of 4 | 0.7 | 290k | 101k |

- **A small change costs 1.4 times the tokens.** All three kit runs built the flag at once with a test and named their checks. No run without the kit wrote a test.
- **A port is never small.** All three kit runs wrote a proposal before any code. Without that sentence in the skill, the same model built the port at once in two of three runs.
- **The closing block is written as plain lines** in four of six kit runs (`**Next:**` without the list dash), so the "closing block" column counts them as missing.
