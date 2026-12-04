#!/bin/sh
# Fallback for the weekly self-update when no Claude secret is set (ADR 0020).
# Opens one "self-update" issue that a GitHub coding agent (Copilot, Claude or Codex) can take.
# Needs GH_TOKEN (the workflow token) and GITHUB_REPOSITORY. AGENT_ASSIGN_TOKEN is optional:
# a user token that assigns the issue to Copilot automatically. The workflow token cannot do that.
set -eu

repo="$GITHUB_REPOSITORY"
label="self-update"
today="$(date -u +%Y-%m-%d)"

open="$(gh api "repos/$repo/issues?state=open&labels=$label&per_page=1" --jq '.[0].number // empty')"
if [ -n "$open" ]; then
  echo "::notice::Self-update issue #$open is still open. Nothing new created."
  exit 0
fi

gh api "repos/$repo/labels/$label" >/dev/null 2>&1 ||
  gh api "repos/$repo/labels" -f name="$label" -f color=0e8a16 -f description="Weekly kit maintenance" >/dev/null

body="Weekly self-update check, $today.

Follow \`docs/maintenance.md\` exactly. Open a PR only if the kit needs a change. If nothing needs to change, comment \"No change needed\" and close this issue.

To start, pick one:

- Assign this issue to Copilot, Claude or Codex in the Assignees menu. These agents appear there only with a paid GitHub Copilot plan that has the coding agent turned on (Claude and Codex: also the partner agent, in your Copilot settings).
- No Copilot plan: add the repository secret \`CLAUDE_CODE_OAUTH_TOKEN\` (run \`claude setup-token\`, uses your Claude plan), then run the self-update workflow again. Or ask your own agent to follow \`docs/maintenance.md\`."

num="$(gh api "repos/$repo/issues" -f title="chore: weekly self-update check ($today)" -f body="$body" -f "labels[]=$label" --jq .number)"

if [ -n "${AGENT_ASSIGN_TOKEN:-}" ]; then
  if GH_TOKEN="$AGENT_ASSIGN_TOKEN" gh api "repos/$repo/issues/$num/assignees" -f 'assignees[]=copilot-swe-agent[bot]' \
    --jq '.assignees | length > 0' 2>/dev/null | grep -q true; then
    echo "::notice::Issue #$num opened and assigned to Copilot."
    exit 0
  fi
  echo "::warning::Issue #$num opened, but Copilot could not be assigned. Check AGENT_ASSIGN_TOKEN and your Copilot plan."
  exit 0
fi
echo "::notice::Issue #$num opened. Assign it to a coding agent to run the check. Or add the CLAUDE_CODE_OAUTH_TOKEN secret."
