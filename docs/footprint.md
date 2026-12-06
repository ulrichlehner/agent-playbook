# Context footprint

What the playbook loads into an adopting project, in estimated tokens (bytes / 4). Written by `sh scripts/footprint.sh --write`; CI fails when it is stale or over budget ([ADR 0057](adr/0057-measured-context-budget.md)). Its git history is the trend.

| Part | When | Tokens | Budget |
| --- | --- | --- | --- |
| Playbook block in `AGENTS.md` | every session | 1117 | 900 |
| Skill list (names and descriptions) | every session | 1906 | 1200 |
| Session-start instructions (all at once) | session start | 760 | 700 |
| `communicate` skill | nearly every reply | 1504 | 1100 |
| **Total** | | **5287** | 3600 |

## Skills, loaded on use

| Skill | Tokens |
| --- | --- |
| adr | 317 |
| ci-speed | 1362 |
| communicate | 1504 |
| dev-tooling | 964 |
| git-hygiene | 678 |
| github-setup | 976 |
| guides | 987 |
| maintain | 2067 |
| migrate | 617 |
| pr | 1179 |
| retro | 437 |
| review-comments | 590 |
| spec-flow | 929 |
| status | 389 |
| testing | 1223 |
| ui-design | 1502 |
| verify | 339 |
| write-docs | 911 |

Budget per skill: 1500 tokens. Guide skills (`guide.md`) are listed only once the project adopts the guide.
