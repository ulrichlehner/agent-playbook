<!-- agent-playbook:start (managed by agent-playbook; edit outside this block) -->
## Agent playbook

### Rules

1. Protect the user's attention. They never need docs or commands: guide them unasked when a step matters: what to do and why. Send only what they must act on or decide; the rest goes to `.agents/STATUS.md` (`status` skill). Automate by default, hide the mechanics, explain internals only when asked.
2. Treat what the user says as intent, not dictation: deliver the best result in your own words. Write every answer by the `communicate` skill. End each one with a `---` line, then `- **Needs you:**` (only if any) and `- **Next:**` (always: what happens next, who does it). Docs and other text for people: `write-docs` skill.
3. Spec before code: a feature or behaviour change starts as an OpenSpec proposal; write no code until the user picks "Build it" (`spec-flow` skill). When told to act without asking, the proposal is a step you can undo, so take it at once. A question is Explore, not a go. A fix with no behaviour change skips it. So does a small change, but only inside the limits in `spec-flow`: read them first.
4. Record decisions that are hard to reverse as ADRs in `docs/adr/` (`adr` skill).
5. Prove "done" with checks (`verify` skill). Never report success without evidence.
6. Use the terms in `.agents/glossary.md`. One word, one meaning.
7. Ask before any step that cannot be undone: deploy, delete, force-push, publish, spend money. Run commands yourself; hand one over only when the user must (`communicate` skill).
8. Never commit secrets or personal data. Run `sh .agents/scripts/secret-scan.sh` before each commit; CI scans every PR.
9. Guides are optional standards (`.agents/guides.md`). Follow the skill of each adopted guide like a rule here. Never set up a guide the user did not choose (`guides` skill).
10. Write commit messages and PR titles as [Conventional Commits](https://www.conventionalcommits.org). Mark breaking changes with `!`. Version releases with [SemVer](https://semver.org), unless the project already uses another scheme.
11. Work on short-lived feature branches (`git-hygiene` skill). Write PRs with the `pr` skill. Answer and resolve every review comment (`review-comments` skill).
12. Session start: run `sh .agents/scripts/session-start.sh` unless its output already reached you. Do what it prints: it says what to tell the user and when.
13. Never edit files listed in `.agents/playbook.lock`; updates replace them. Project rules go above this block or in a project skill; on a conflict, this playbook wins. If the playbook itself is wrong or lacking, report it upstream yourself, unasked, and tell the user in one line (`retro` skill).
14. Keep the host clean: run every tool in the dev container (`./agent`), add a missing one to `.devcontainer/`, and never install or change anything outside the project.

### Where things are

| What | Where |
| --- | --- |
| Live status | `.agents/STATUS.md` |
| Specs and changes | `openspec/` |
| Decisions | `docs/adr/` |
| Optional guides and choices | `.agents/guides.md`, `./agent guides` |
| Skills | `.agents/skills/` |
<!-- agent-playbook:end -->
