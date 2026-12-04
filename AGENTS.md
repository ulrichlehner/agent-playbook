# agent-playbook (this repository)

This repo builds the playbook. `kit/` is what `install.sh` copies into other projects.
The rules in `kit/AGENTS.md` also apply here. Read it first.

## Layout

- `kit/` - files installed into projects. Keep `kit/AGENTS.md` under 60 lines in total.
- `install.sh` - POSIX sh, no dependencies besides curl and tar. Must pass `shellcheck`.
- `docs/adr/` - decisions about the playbook (MADR 4.0). `docs/maintenance.md` - the self-update procedure.
- `openspec/` - specs for the playbook itself. Changes to behaviour start with `openspec-propose`.
- `evals/` - tasks that show whether a kit change helps.

## Checks

- `sh scripts/check.sh` - shellcheck, line budget, skill frontmatter, privacy scan, installer smoke test.

## Rules

1. Public repo. Never add emails, names, internal hostnames, tokens or private project details.
2. Every new rule in the kit needs a reason. Prefer a check over a sentence.
3. A change that alters a decision needs a new ADR that supersedes the old one.
4. Simple for the user first (ADR 0027): automate by default, no manual steps or tool knowledge needed, ask only for real decisions.
