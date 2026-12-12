# Context footprint

What the playbook loads into an adopting project, in estimated tokens (bytes / 4). Written by `sh scripts/footprint.sh --write`; CI fails when it is stale or over budget ([ADR 0057](adr/0057-measured-context-budget.md)). Its git history is the trend.

| Part | When | Tokens | Budget |
| --- | --- | --- | --- |
| Playbook block in `AGENTS.md` | every session | 760 | 800 |
| Skill list (names and descriptions) | every session | 1013 | 1100 |
| Session-start instructions (all at once) | session start | 634 | 650 |
| `communicate` skill | nearly every reply | 1011 | 1050 |
| **Total** | | **3418** | 3500 |
| Skill list of all guides, once adopted | every session | 273 | |
| **Total with every guide adopted** | | **3691** | |

The project's own part of `AGENTS.md` and its own skills come on top. `playbook-check.sh` warns when that part of `AGENTS.md` passes 1500 tokens.

## Skills, loaded on use

| Skill | Tokens |
| --- | --- |
| adr | 304 |
| communicate | 1011 |
| git-hygiene | 661 |
| guides | 1088 |
| pr | 1320 |
| retro | 647 |
| review-comments | 644 |
| spec-flow | 1290 |
| status | 421 |
| verify | 490 |
| write-docs | 852 |
| ci-speed | 1299 |
| dev-tooling | 1129 |
| github-setup | 1125 |
| maintain | 1499 |
| testing | 1365 |
| ui-design | 1458 |

Budget per skill: 1500 tokens. Guide skills (`guide.md`) are listed only once the project adopts the guide.

## A whole task

The table above is what loads. This is what a task costs from start to finish, measured by `sh evals/run.sh` at 0.47.0 (3 runs each, `evals/results/0.47.0.md`).

| Task | Tokens with the kit | Without | Points with the kit | Without |
| --- | --- | --- | --- | --- |
| Small feature | 525k | 118k | 4.7 of 5 | 1.3 of 5 |
| Bug fix | 501k | 152k | 2.3 of 5 | 1.0 of 5 |
| Port plan | 296k | 176k | 3.7 of 5 | 1.0 of 5 |

A small feature costs about 4.4 times the tokens with the kit, and scores 4.7 against 1.3. Most tokens are cache reads over more turns.
