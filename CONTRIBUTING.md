# Contributing

1. Open an issue that states the problem in two or three sentences.
2. For a behaviour change, add an OpenSpec change: `openspec/changes/<name>/` (`/openspec-propose`).
3. If the change alters a decision, add an ADR in `docs/adr/` that supersedes the old one.
4. Write commits and the PR title as Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:` ...). `sh scripts/check-commits.sh origin/main` checks them.
5. Run `sh scripts/check.sh` before you open a PR.
6. Keep `kit/AGENTS.md` under 60 lines. Put detail into a skill.

Write in simplified technical English: short sentences, active voice, one word for one meaning (see `kit/.agents/glossary.md`).
