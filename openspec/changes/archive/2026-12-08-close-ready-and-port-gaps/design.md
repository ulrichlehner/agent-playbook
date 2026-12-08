## Context

PR 185 added the Stop hook and PR 190 added `before-stop.sh --check` for sessions where hooks do not run. Both look at one PR, the one on the current branch. The Portfolio Lens reply named two PRs, and in a project thread the reply is posted by a tool call, before any Stop hook could fire. So the last guard is the skill text and the command it names.

## Decisions

### Close the wording, not add a hook

No hook sees a reply that leaves through a harness tool, so a check on the words is not possible everywhere. The loophole was the sentence "if a check is still running when you must answer, say so". It becomes: "ready once CI finishes" is calling it ready; say "not ready yet, <check> still runs" instead. Same length.

### `--check` takes PR numbers

`before-stop.sh --check 122 123` checks each PR by number with the same REST calls and prints one line per PR. With no number it keeps today's behaviour (the current branch's PR), so nothing that calls it now changes.

### Port rule lives in `spec-flow`

The `testing` guide is optional and only loaded where adopted, but every project writes plans through `spec-flow`. One rule there: a plan that ports, rewrites or migrates code moves its tests with each step, keeps coverage at least as high, and keeps the old code until every old test has a twin. The plan's tasks list the test work, so the user sees it on the first card, not after asking.

## Risks

- A rule in a skill can still be skipped. The eval tasks measure it; if it fails again, the next step is a check in `pr-text` for "ready" next to "once"/"after" in PR comments, which only covers GitHub text.
