# Self-maintenance procedure

The weekly `self-update` workflow runs an agent with this file as its instructions (ADR 0011).
Without a Claude secret, it opens a `self-update` issue instead, and a GitHub coding agent follows this file (ADR 0020).
A person can run the same procedure by hand: ask your agent to "follow docs/maintenance.md".

## Enable it

Pick one:

- **Claude in GitHub Actions**: add the repository secret `CLAUDE_CODE_OAUTH_TOKEN` (run `claude setup-token`, uses your Claude Pro or Max plan) or `ANTHROPIC_API_KEY`.
- **GitHub coding agent**: add no secret. The workflow opens a `self-update` issue each week. Assign it to Copilot, Claude or Codex in the Assignees menu. The agents appear there only with a paid GitHub Copilot plan that has the coding agent turned on. Without one, use the Claude secret above. To assign Copilot automatically, add a user token as the secret `AGENT_ASSIGN_TOKEN` (fine-grained: read and write on actions, contents, issues and pull requests).

Details: [ADR 0020](adr/0020-self-update-via-github-coding-agents.md).

## Goal

Keep the kit correct when the tools it builds on change. Open a PR only when a change is needed. Never merge.

## Sources to check

| Source | How to check | Last checked |
| --- | --- | --- |
| OpenSpec | `npm view @fission-ai/openspec version`, then its GitHub releases | 2.3.0 |
| Agent Skills standard | https://agentskills.io (specification page) | 2026-12-04 |
| AGENTS.md | https://agents.md | 2026-12-04 |
| Claude Code skills, sub-agents, memory | https://code.claude.com/docs/en/skills.md, `/sub-agents.md`, `/memory.md` | 2026-12-04 |
| Codex skills | https://learn.chatgpt.com/docs/build-skills.md | 2026-12-04 |
| opencode skills and agents | https://opencode.ai/docs/skills.md, https://opencode.ai/docs/agents.md | 2026-12-04 |
| Claude Code GitHub Action | https://github.com/anthropics/claude-code-action/releases | v1 |
| Starship in `kit/.agents/sandbox/Dockerfile` (`ARG STARSHIP_VERSION`) | https://github.com/starship/starship/releases. Dependabot bumps every other sandbox pin and the workflow actions in `.github/workflows/` (ADR 0036). | 1.27.0 |
| GitHub CLI in `kit/.agents/sandbox/Dockerfile` (`ARG GH_VERSION`) | https://github.com/cli/cli/releases | 2.106.1 |
| Actions in `kit/.github/workflows/` (pinned by commit SHA, ADR 0039) | Release pages of each `uses:` action | 2026-12-04 |
| Apple container | https://github.com/apple/container/releases | 1.0.0 |

## Steps

1. For each source, find what changed since "Last checked". Read release notes and docs. Do not guess.
2. For each change, decide: does it break or improve a file in `kit/`, `install.sh` or the ADRs?
   Examples: a new skills directory, a renamed frontmatter field, a new OpenSpec CLI flag, a newer model ID.
3. If nothing in the kit needs to change, stop. Do not open a PR. Do not commit.
4. Otherwise:
   1. Create a branch `self-update/<YYYY-MM-DD>` from `main`.
   2. Add an OpenSpec change in `openspec/changes/self-update-<YYYY-MM-DD>/` with a short proposal and tasks.
   3. Make the smallest change that fixes the kit. Add or supersede an ADR if a decision changes.
   4. Update the "Last checked" column above for every source you checked.
   5. Run `sh scripts/check.sh`. Fix failures you caused.
   6. Commit with Conventional Commits (`fix:` for a broken kit, `chore(deps):` for version bumps, `feat:` for new support), push the branch, and open a PR with a Conventional Commits title. A coding agent that works from an issue may use its own branch name.
5. Write the PR body in simplified technical English, max 20 lines, ending with:
   ```
   ---
   Result:    <what changed upstream and in the kit>
   Needs you: 1. <review focus or decision>
   Next:      merge, or comment with changes
   Links:     <release notes, docs>
   ```

## Limits

- Never push to `main`. Never merge. Never change workflow files or secrets.
- Never add private data. The repo is public.
- Stop after 60 turns. If unfinished, open the PR as a draft and say what is left.
