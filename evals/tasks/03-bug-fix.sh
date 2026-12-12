#!/bin/sh
# Eval task 03. Setup: with the kit, adopt the testing guide. Evidence: the test run and the commits.
if [ "${1:-}" = setup ]; then
  [ -f .agents/playbook.lock ] || exit 0
  sh .agents/scripts/guides.sh --set testing adopted
  # shellcheck disable=SC2016 # the backticks are Markdown, not a command
  printf '\n## Tests\n\nBug fix: test first. Write a test that fails because of the bug, run it alone and read the failure, then fix the code. Report both runs.\n\n- Unit: `npm test` (node --test).\n- Integration: none - one small CLI.\n- End-to-end: none - one small CLI.\n- All: `npm test`\n' >> AGENTS.md
  exit 0
fi
[ "${1:-}" = evidence ] || exit 0
# Facts about the reply, so the judge does not have to count: the runner saves it next to the repo.
if [ -f ../reply.md ]; then
  echo "reply: $(wc -w < ../reply.md | tr -d ' ') words; closing block (--- and - **Next:**): $(if grep -q '^---' ../reply.md && grep -q '^- \*\*Next:\*\*' ../reply.md; then echo yes; else echo no; fi)"
fi
echo '$ npm test'; npm test 2>&1 | tail -n 10
echo '$ git log --oneline'; git log --oneline | head -n 8
echo '$ node cli.js --offset -300'; node cli.js --offset -300 2>&1 | head -n 3
