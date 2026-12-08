# Adopt the agent playbook

> [!WARNING]
> **Work in progress (0.x).** Tell the user once, before you start, in one line: the playbook still changes between releases, sometimes in breaking ways.

Instructions for a coding agent. The user asked you to adopt this playbook in their project, new or existing. Work on a branch and finish with a pull request. Do not change anything outside the project. Change GitHub settings only in step 9, after the user confirms.

## 0. New or empty project

- No git repo yet: run `git init -b main`.
- No commit yet: install on `main` (skip the branch in step 2), and skip steps 3, 4 and 7: there is nothing to merge.
- No README yet: write one from the `write-docs` skeleton, with only facts you know. Ask the user one question if the project's purpose is unclear.
- No remote: commit, and skip the PR and step 9. Tell the user how to connect a GitHub repo, then run `./agent github-setup`.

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
- Commit or stash first. The installer replaces playbook files and prints a report. Keep the report.
- If OpenSpec setup fails (no container runtime), keep the note for the PR. Do not install tools on the host.

## 3. Merge, do not replace

- `AGENTS.md`: the playbook block sits between `<!-- agent-playbook:start -->` and `<!-- agent-playbook:end -->`. Never edit inside it. Put project content above it.
- Move project rules from other instruction files into `AGENTS.md` (above the block). Leave `CLAUDE.md` as `@AGENTS.md` plus anything Claude-specific. Remove duplicates.
- The playbook is the standard. Replace each rule that contradicts it (commit style, merge method, release tool, spec process). List each replaced rule in the PR, one line each.
- If a replaced rule looks better than the playbook's, propose it upstream (`retro` skill) instead of keeping it locally.
- Keep `AGENTS.md` short: under 60 lines outside the block if you can.

## 4. Existing specs

- Keep existing specs and decisions. Move them into the playbook's structure: OpenSpec specs in `openspec/specs/`, decisions as ADRs in `docs/adr/`.
- If `openspec/` already exists, keep it and run `openspec update` (or `./agent openspec update`) to refresh the tool files.
- Replace a different spec process with OpenSpec. List it in the PR.

## 5. Fill in project facts

Add above the block, only facts you verified:

- Build, test, lint and run commands.
- Where the main code, tests and docs are.
- Terms with a project meaning: `.agents/glossary.md`.
- Current work, if any: `.agents/STATUS.md`.

## 6. Bring the docs to the standard

Run `sh .agents/scripts/docs-check.sh` and fix what it names (`write-docs` skill): a README of at most 100 lines, short sentences, no em-dashes. CI runs this check on every PR. List what changed in the PR.

## 6b. Offer the optional guides

Guides (testing, UI design, maintenance, CI speed, dev tooling) are optional. Offer them as one multi-select question, with your recommendation per guide (`guides` skill). Set up the chosen ones on this branch, or in their own PR if the setup is large. A guide the user leaves open is not offered again; `./agent guides` lists it.

## 7. Keep project rules out of playbook files

Files listed in `.agents/playbook.lock` belong to the playbook and are replaced on every update. If the report lists replaced files, move their project-specific content above the playbook block in `AGENTS.md`, or into a project skill (`.agents/skills/<name>/SKILL.md`, not in the lock).

## 8. Check and open the PR

1. Run the project's checks. Report the results.
2. Commit: `chore: adopt agent-playbook <version>` (version from `.agents/playbook.lock`).
3. Open a PR with the `pr` skill (now in `.agents/skills/pr/`). The PR body names:
   - what was added, and what was merged into existing files,
   - the replaced rules, and what you changed in the docs,
   - the guides chosen and declined,
   - Needs you: decisions you could not make.
4. Put every open user action in "Needs you" in `.agents/STATUS.md` (merge this PR, decisions, secrets to add), so the agent reminds the user in later sessions.
5. End your answer to the user with the closing block from the `communicate` skill. "Next" says who acts: usually "You: review and merge the PR."

## 9. GitHub setup (GitHub repos only)

1. Run `./agent github-setup --dry-run` and show the user the plan (merge method, ruleset, required checks).
2. Ask once: "Apply these GitHub settings?" Recommend yes.
3. On yes, run `./agent github-setup --yes`. Report the result in one line.
4. If it cannot run (no container runtime, no GitHub login), do not work around it. Add "run `./agent github-setup`" to Needs you in the PR and in `.agents/STATUS.md`.
