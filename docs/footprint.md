# Context footprint

What the playbook loads into an adopting project, in estimated tokens (bytes / 4). Written by `sh scripts/footprint.sh --write`; CI fails when it is stale or over budget ([ADR 0057](adr/0057-measured-context-budget.md)). Its git history is the trend.

| Part | When | Tokens | Budget |
| --- | --- | --- | --- |
| Playbook block in `AGENTS.md` | every session | 747 | 800 |
| Skill list (names and descriptions) | every session | 1013 | 1100 |
| Session-start instructions (all at once) | session start | 630 | 650 |
| `communicate` skill | nearly every reply | 999 | 1050 |
| **Total** | | **3389** | 3500 |
| Skill list of all guides, once adopted | every session | 273 | |
| **Total with every guide adopted** | | **3662** | |

The project's own part of `AGENTS.md` and its own skills come on top. `playbook-check.sh` warns when that part of `AGENTS.md` passes 1500 tokens.

## Skills, loaded on use

| Skill | Tokens |
| --- | --- |
| adr | 304 |
| communicate | 999 |
| git-hygiene | 655 |
| guides | 1085 |
| pr | 1359 |
| retro | 620 |
| review-comments | 647 |
| spec-flow | 995 |
| status | 421 |
| verify | 473 |
| write-docs | 858 |
| ci-speed | 1300 |
| dev-tooling | 941 |
| github-setup | 1130 |
| maintain | 1499 |
| testing | 1275 |
| ui-design | 1455 |

Budget per skill: 1500 tokens. Guide skills (`guide.md`) are listed only once the project adopts the guide.

## A whole task

The table above is what loads. This is what a task costs from start to finish, measured by `sh evals/run.sh` at 0.47.0 (3 runs each, `evals/results/0.47.0.md`).

| Task | Tokens with the kit | Without | Points with the kit | Without |
| --- | --- | --- | --- | --- |
| Small feature | 525k | 118k | 4.7 of 5 | 1.3 of 5 |
| Bug fix | 501k | 152k | 2.3 of 5 | 1.0 of 5 |
| Port plan | 296k | 176k | 3.7 of 5 | 1.0 of 5 |

A small feature costs about 4.4 times the tokens with the kit, and scores 4.7 against 1.3. Most tokens are cache reads over more turns.
