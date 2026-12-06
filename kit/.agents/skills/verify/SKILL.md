---
name: verify
description: Prove that a change works before reporting it done. Find and run the project's checks (tests, lint, type check, build), and attach the evidence. Use at the end of every task and before any "done" report.
---

# Verify

"Done" means proven. A report without evidence is "unverified", not "done".

## Find the checks

Look in this order and use the first match:
1. The "Tests" and "Checks" sections in AGENTS.md (`testing` guide, where adopted).
2. `package.json` scripts (`test`, `lint`, `typecheck`, `build`), `Makefile`, `justfile`, `Taskfile.yml`.
3. Language defaults: `pytest`, `go test ./...`, `cargo test`, `mvn test`.
4. CI workflow files in `.github/workflows/`.

If you find checks that AGENTS.md does not list, propose adding them to a "Checks" section.

## Run

1. Run only the checks that cover the changed files first. Run the full suite once at the end.
2. Run tests in the dev container: `./agent sh -c '<command>'`.
3. If a check fails, fix it if your change caused it. Do not skip, disable or weaken a test to make it pass.
4. If a check was already failing before your change, report it. Do not fix unrelated failures without asking.
5. For UI changes, add a screenshot or a short description of what you looked at.
6. After a change to `.devcontainer/`, start the container the way the editor does, not only with `./agent`: the dev container CLI (`devcontainer up`, then `devcontainer exec` the checks) or the CI job with `devcontainers/ci`. Never make it pass with a step the editor does not run.

## Evidence

Report each check as one line: `<command> -> pass | fail (<short reason>)`.
