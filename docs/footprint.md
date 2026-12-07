# Context footprint

What the playbook loads into an adopting project, in estimated tokens (bytes / 4). Written by `sh scripts/footprint.sh --write`; CI fails when it is stale or over budget ([ADR 0057](adr/0057-measured-context-budget.md)). Its git history is the trend.

| Part | When | Tokens | Budget |
| --- | --- | --- | --- |
| Playbook block in `AGENTS.md` | every session | 899 | 900 |
| Skill list (names and descriptions) | every session | 1103 | 1200 |
| Session-start instructions (all at once) | session start | 684 | 700 |
| `communicate` skill | nearly every reply | 1010 | 1100 |
| **Total** | | **3696** | 3700 |

## Skills, loaded on use

| Skill | Tokens |
| --- | --- |
| adr | 304 |
| communicate | 1010 |
| git-hygiene | 655 |
| github-setup | 938 |
| guides | 977 |
| migrate | 597 |
| pr | 1256 |
| retro | 620 |
| review-comments | 570 |
| spec-flow | 888 |
| status | 369 |
| verify | 460 |
| write-docs | 858 |
| ci-speed | 1295 |
| dev-tooling | 941 |
| maintain | 1499 |
| testing | 1275 |
| ui-design | 1431 |

Budget per skill: 1500 tokens. Guide skills (`guide.md`) are listed only once the project adopts the guide.
