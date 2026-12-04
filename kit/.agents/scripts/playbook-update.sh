#!/bin/sh
# Update the agent playbook to its latest release (ADR 0025). Used by .github/workflows/playbook-update.yml.
#
#   sh .agents/scripts/playbook-update.sh
#
# Writes GitHub Actions outputs: update=true|false, version, conflicts=true|false.
# Writes the PR body to $RUNNER_TEMP/playbook-update.md. Needs GH_TOKEN for the release lookup.
set -eu

REPO="${AGENT_PLAYBOOK_REPO:-ulrichlehner/agent-playbook}"
out="${GITHUB_OUTPUT:-/dev/stdout}"
body="${RUNNER_TEMP:-/tmp}/playbook-update.md"

current="$(awk '$1=="version" {print $2}' .agents/playbook.lock 2>/dev/null || true)"
latest="$(gh api "repos/$REPO/releases/latest" --jq .tag_name)"
if [ "v${current#v}" = "$latest" ]; then
  echo "update=false" >> "$out"
  echo "::notice::agent-playbook is up to date ($latest)."
  exit 0
fi

report="$(mktemp)"
curl -fsSL "https://raw.githubusercontent.com/$REPO/$latest/install.sh" |
  AGENT_PLAYBOOK_REPO="$REPO" AGENT_PLAYBOOK_REF="$latest" AGENT_NO_INSTALL=1 sh -s -- --no-openspec --skip-workflows > "$report" 2>&1

conflicts="$(find . -name '*.playbook-new' -not -path './.git/*' | sed 's|^\./||' | sort)"
skipped="$(sed -n '/^Skipped workflow files/,/^---/p' "$report" | grep '^  - ' || true)"
notes="$(gh api "repos/$REPO/releases/tags/$latest" --jq .body 2>/dev/null | sed 's/^#/###/' || true)"

{
  echo "Updates the agent playbook from ${current:-unknown} to $latest. [All changes](https://github.com/$REPO/compare/v${current#v}...$latest)."
  echo
  echo "## Release notes"
  echo
  echo "${notes:-See https://github.com/$REPO/releases/tag/$latest}"
  echo
  echo "## Checks"
  echo
  echo "- Installer run with \`--no-openspec --skip-workflows\` -> pass"
  echo "- Checks do not start on PRs opened by GitHub Actions. Push a commit or close and reopen this PR to run them."
  echo
  echo "---"
  echo "Result:    the playbook files match $latest."
  if [ -n "$conflicts" ]; then
    echo "<!-- conflicts -->"
    echo "Needs you: merge each file with its \`.playbook-new\` copy, then delete the copy. Or ask your agent: \"resolve the .playbook-new files\"."
    printf '%s\n' "$conflicts" | sed 's/^/           - /'
    echo "<!-- /conflicts -->"
  fi
  if [ -n "$skipped" ]; then
    echo "Needs you: workflow files were not changed (the Actions token cannot). Run the installer once by hand to update them:"
    printf '%s\n' "$skipped" | sed 's/^  - /           - /'
  fi
  echo "Next:      merge. The next push to the default branch checks for a newer release."
} > "$body"

{ echo "update=true"; echo "version=$latest"; [ -n "$conflicts" ] && echo "conflicts=true" || echo "conflicts=false"; } >> "$out"
