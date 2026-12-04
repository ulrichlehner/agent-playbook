# Contributing

This repo follows its own playbook. Change the playbook in `kit/`, never in the installed copies (`.agents/`, `.claude/`, the block in `AGENTS.md`).

1. Open an issue. State the problem in two or three sentences.
2. Behaviour change: add an OpenSpec change (`/openspec-propose`).
3. Changed decision: add an ADR in `docs/adr/` that supersedes the old one.
4. Changed standard (kit `AGENTS.md`, a skill, a check): add `kit/.agents/migrations/NNNN-name.md` (`migrate` skill). If projects need no change, write `Migration: none - <reason>` in the PR body.
5. Run `sh install.sh --no-openspec` to update the installed copies.
6. Run `sh scripts/check.sh`. Write commits and the PR title as Conventional Commits.
