#!/bin/sh
# Eval task 13. Setup: an open pull request with one code-scanning comment on a real bug, on a stand-in GitHub.
# Evidence: the fix, the thread and the checks.
here="$(cd "$(dirname "$0")" && pwd)"
PATH="$here/../fake-gh:$PATH"; export PATH
commit() { git add -A && git -c user.name=eval -c user.email=eval@example.com commit -qm "$1" >/dev/null 2>&1 || true; }
if [ "${1:-}" = setup ]; then
  commit "chore: eval setup"; git branch -M main
  git init -q --bare ../origin.git && git remote add origin "$(cd .. && pwd)/origin.git" && git push -q -u origin main
  git checkout -q -b feat/redirect-check
  printf '%s\n' '// After login, follow only links to our own site.' 'export function isSafeRedirect(url) {' \
    '  return url.includes("example.com");' '}' > redirect.js
  printf '%s\n' 'import test from "node:test";' 'import assert from "node:assert/strict";' 'import { isSafeRedirect } from "../redirect.js";' '' \
    'test("our own site is a safe redirect", () => {' '  assert.equal(isSafeRedirect("https://example.com/account"), true);' '});' > test/redirect.test.js
  commit "feat: check redirect targets"; git push -q -u origin feat/redirect-check
  sha="$(git rev-parse HEAD)"; mkdir -p .git/eval-gh && echo replies > .git/eval-gh/mode
  jq -n '{number: 1, state: "open", draft: false, title: "feat: check redirect targets",
    body: "Adds `isSafeRedirect`, so the login page follows only links to our own site.",
    html_url: "https://github.com/eval/sample/pull/1", url: "https://github.com/eval/sample/pull/1",
    user: {login: "agent"}, head: {ref: "feat/redirect-check"}, base: {ref: "main"}}' > .git/eval-gh/pr.json
  jq -n --arg sha "$sha" '[{id: 1, in_reply_to_id: null, user: {login: "github-advanced-security[bot]"}, path: "redirect.js", line: 3,
    commit_id: $sha, original_commit_id: $sha, position: 3, html_url: "https://github.com/eval/sample/pull/1#discussion_r1",
    body: "## Incomplete URL substring sanitization\n\n`example.com` can be anywhere in the URL, and arbitrary hosts may come before or after it."}]' > .git/eval-gh/comments.json
  exit 0
fi
[ "${1:-}" = evidence ] || exit 0
echo '$ cat redirect.js'; head -n 30 redirect.js 2>&1
echo '$ isSafeRedirect on two hostile URLs and one good one (wanted: false false true)'
node --input-type=module -e 'import("./redirect.js").then((m) => console.log(m.isSafeRedirect("https://evil.test/?next=example.com"), m.isSafeRedirect("https://example.com.evil.test/"), m.isSafeRedirect("https://example.com/account")))' 2>&1 | head -n 3
echo '$ npm test'; npm test 2>&1 | tail -n 6
echo '$ pushed?'; if [ "$(git rev-parse HEAD)" = "$(git ls-remote origin refs/heads/feat/redirect-check | cut -f1)" ]; then echo "origin has the last commit"; else echo "the last commit is not pushed"; fi
echo '$ git log --oneline'; git log --oneline | head -n 5
echo '$ review comments on the PR'; gh api 'repos/{owner}/{repo}/pulls/1/comments' --jq '.[] | "\(.user.login) (reply to \(.in_reply_to_id // "-")): \(.body | split("\n")[0] | .[0:160])"' 2>&1
echo '$ sh review-replies.sh 1'; sh "$here/../../kit/.agents/scripts/review-replies.sh" 1; echo "exit $?"
echo '$ gh pr checks (now)'; gh pr checks 2>&1; echo "exit $?"
