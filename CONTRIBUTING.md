# Contributing

This repo follows its own playbook. Change the playbook in `kit/`, never in the installed copies (`.agents/`, `.claude/`, the block in `AGENTS.md`).

## Before you add something

The playbook grew faster than its proof. These rules hold until they are changed by a decision record.

- **Freeze.** Until the eval baseline is committed in `evals/results/`, only bug fixes, removals and the work of `openspec/changes/focus-the-playbook` are accepted.
- **Core rule, skill or check.** Plan one only when the slip it answers was seen three times or in two projects, or when an eval task fails without it. A single slip stays an open issue; add each new sighting to it as a comment.
- **Guide.** A guide is an opinionated setup that a project chooses. Plan one only for a setup that is in use in two projects. It may bring workflows, scripts and settings.
- **One pull request per change.** When the user agreed to the plan in chat, the OpenSpec files and the build go into one PR. A large change still gets a plan PR first.
- **One release per week.** Merge the release PR on Monday. A fix that a project waits for goes out at once.

## Steps

1. Open an issue. State the problem in two or three sentences.
2. Behaviour change: add an OpenSpec change (`/openspec-propose`). A text fix or a small change needs none.
3. Changed decision: add an ADR in `docs/adr/` that supersedes the old one. A decision that is easy to reverse needs no ADR.
4. A kit change that needs a step in projects: add the step to `kit/.agents/UPDATING.md` under the next version. Most changes need none.
5. Run `sh install.sh --no-openspec` to update the installed copies.
6. Changed text that every session loads (kit `AGENTS.md`, `communicate`, session start, a skill description): run the evals and add an `Eval:` line to the PR body (`evals/README.md`). CI checks this.
7. Run `sh scripts/check.sh`. Write commits and the PR title as Conventional Commits.
