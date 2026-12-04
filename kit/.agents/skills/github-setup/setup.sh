#!/bin/sh
# Apply the playbook's GitHub repository standard (ADR 0018). Safe to run again.
#
#   sh .agents/skills/github-setup/setup.sh [--repo owner/name] [--checks "a,b"] [--approvals N] [--dry-run]
#
# Needs: gh (logged in, or GH_TOKEN with admin rights on the repo). Run on the host or with ./ap shell.
set -eu

REPO=""; CHECKS=""; APPROVALS=0; DRY=0
while [ $# -gt 0 ]; do
  case "$1" in
    --repo) REPO="$2"; shift 2 ;;
    --checks) CHECKS="$2"; shift 2 ;;
    --approvals) APPROVALS="$2"; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    -h|--help) sed -n '2,7p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done

command -v gh >/dev/null 2>&1 || { echo "gh is required (it is in the sandbox: ./ap shell)" >&2; exit 1; }

if [ -z "$REPO" ]; then
  url="$(git remote get-url origin 2>/dev/null || true)"
  REPO="$(printf '%s' "$url" | sed -E 's#^(https://|git@)github\.com[:/]##; s#\.git$##')"
  case "$REPO" in */*) ;; *) echo "Cannot detect the repo. Use --repo owner/name." >&2; exit 1 ;; esac
fi

DEFAULT_BRANCH="$(gh api "repos/$REPO" --jq .default_branch)"

# Required checks: the check runs of the most recent pull request (they run on PRs, not only on main).
if [ -z "$CHECKS" ]; then
  sha="$(gh api "repos/$REPO/pulls?state=all&per_page=1" --jq '.[0].head.sha // empty')"
  if [ -n "$sha" ]; then
    CHECKS="$(gh api "repos/$REPO/commits/$sha/check-runs" --jq '[.check_runs[].name] | unique | join(",")')"
  fi
fi

checks_json=""
old_ifs="$IFS"; IFS=','
for c in $CHECKS; do
  [ -n "$c" ] && checks_json="$checks_json${checks_json:+,}{\"context\":\"$c\"}"
done
IFS="$old_ifs"

RULESET_NAME="agent-playbook: default branch"
rules="{\"type\":\"deletion\"},{\"type\":\"non_fast_forward\"},{\"type\":\"required_linear_history\"},"
rules="$rules{\"type\":\"pull_request\",\"parameters\":{\"required_approving_review_count\":$APPROVALS,\"dismiss_stale_reviews_on_push\":true,\"require_code_owner_review\":false,\"require_last_push_approval\":false,\"required_review_thread_resolution\":true,\"allowed_merge_methods\":[\"squash\"]}}"
[ -n "$checks_json" ] && rules="$rules,{\"type\":\"required_status_checks\",\"parameters\":{\"strict_required_status_checks_policy\":false,\"required_status_checks\":[$checks_json]}}"
ruleset="{\"name\":\"$RULESET_NAME\",\"target\":\"branch\",\"enforcement\":\"active\",\
\"conditions\":{\"ref_name\":{\"include\":[\"~DEFAULT_BRANCH\"],\"exclude\":[]}},\
\"bypass_actors\":[{\"actor_id\":5,\"actor_type\":\"RepositoryRole\",\"bypass_mode\":\"pull_request\"}],\
\"rules\":[$rules]}"

say() { printf '%s\n' "$*"; }
say "Repo:            $REPO (default branch: $DEFAULT_BRANCH)"
say "Merge:           squash only, title = PR title, body = PR body, delete branch, auto-merge on"
say "Actions:         read-only token by default, may open and approve PRs (release-please, self-update)"
say "Ruleset:         no force-push or deletion, linear history, PR required ($APPROVALS approvals), threads resolved"
say "Required checks: ${CHECKS:-none found (run again after the first PR with CI)}"
say "Bypass:          repository admins, through a PR only (lets you merge bot PRs whose checks did not run)"
[ "$DRY" -eq 1 ] && { say "Dry run: nothing changed."; exit 0; }

gh api -X PATCH "repos/$REPO" \
  -F allow_squash_merge=true -F allow_merge_commit=false -F allow_rebase_merge=false \
  -f squash_merge_commit_title=PR_TITLE -f squash_merge_commit_message=PR_BODY \
  -F delete_branch_on_merge=true -F allow_auto_merge=true -F allow_update_branch=true >/dev/null

gh api -X PUT "repos/$REPO/actions/permissions/workflow" \
  -f default_workflow_permissions=read -F can_approve_pull_request_reviews=true >/dev/null

id="$(gh api "repos/$REPO/rulesets" --jq ".[] | select(.name==\"$RULESET_NAME\") | .id" | head -n 1)"
if [ -n "$id" ]; then
  printf '%s' "$ruleset" | gh api -X PUT "repos/$REPO/rulesets/$id" --input - >/dev/null
else
  printf '%s' "$ruleset" | gh api -X POST "repos/$REPO/rulesets" --input - >/dev/null
fi

say "---"
say "Result:    $REPO follows the playbook GitHub standard."
say "Next:      open PRs with a Conventional Commit title; squash-merge them."
