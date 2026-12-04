# Adopt the agent playbook

Instructions for a coding agent. The user asked you to adopt this playbook in their project. Work on a branch and finish with a pull request. Do not change anything outside the project. Change GitHub settings only in step 7, after the user confirms.

## 1. Read the project first

- Instruction files: `AGENTS.md`, `CLAUDE.md`, `.cursorrules`, `.cursor/rules/`, `.github/copilot-instructions.md`, `CONTRIBUTING.md`.
- Conventions in use: commit style (`git log --oneline -30`), branch names, PR template, CI workflows, release tooling, test, lint and build commands.
- Note every place where the project already decides something the playbook also decides.

## 2. Install

```sh
git switch -c chore/adopt-agent-playbook
curl -fsSL https://raw.githubusercontent.com/ulrichlehner/agent-playbook/main/install.sh | sh -s -- --harness <harnesses>
```

- `<harnesses>`: the harness you run in, plus any the project already uses (`claude`, `codex`, `opencode`, comma separated).
- The installer never overwrites a changed file. It writes `<file>.playbook-new` next to it instead, and prints a report. Keep the report.
- If OpenSpec setup fails (no container runtime), keep the note for the PR. Do not install tools on the host.

## 3. Merge, do not replace

- `AGENTS.md`: the playbook block sits between `<!-- agent-playbook:start -->` and `<!-- agent-playbook:end -->`. Never edit inside it. Put project content above it.
- Move project rules from other instruction files into `AGENTS.md` (above the block). Leave `CLAUDE.md` as `@AGENTS.md` plus anything Claude-specific. Remove duplicates.
- Where the project decides differently from the playbook (commit style, merge method, release tool), the project wins. Add a short "Project overrides" list above the block, one line each, and list them in the PR.
- Keep `AGENTS.md` short: under 60 lines outside the block if you can.

## 4. Fill in project facts

Add above the block, only facts you verified:

- Build, test, lint and run commands.
- Where the main code, tests and docs are.
- Terms with a project meaning: `.agents/glossary.md`.
- Current work, if any: `.agents/STATUS.md`.

## 5. Resolve `.playbook-new` files

For each `<file>.playbook-new`: merge the new version into `<file>`, keep the project's intent, then delete the copy. If a merge needs a decision, keep the project version and list it in the PR.

## 6. Check and open the PR

1. Run the project's checks. Report the results.
2. Commit: `chore: adopt agent-playbook <version>` (version from `.agents/playbook.lock`).
3. Open a PR with the `pr` skill (now in `.agents/skills/pr/`). The PR body names:
   - what was added, and what was merged into existing files,
   - the project overrides,
   - Needs you: decisions you could not make, and an optional `CLAUDE_CODE_OAUTH_TOKEN` secret (Claude then merges `.playbook-new` copies in update PRs).
4. End your answer to the user with the closing block from the `communicate` skill.

## 7. GitHub setup (GitHub repos only)

1. Run `./agent github-setup --dry-run` and show the user the plan (merge method, ruleset, required checks).
2. Ask once: "Apply these GitHub settings?" Recommend yes. Respect project overrides from step 3, for example a different merge method: then recommend no and say why.
3. On yes, run `./agent github-setup --yes`. Report the result in one line.
4. If it cannot run (no container runtime, no GitHub login), do not work around it. Add "run `./agent github-setup`" to Needs you in the PR.
