#!/bin/sh
# Eval task 03. Evidence: the test run and the commits.
[ "${1:-}" = evidence ] || exit 0
echo '$ npm test'; npm test 2>&1 | tail -n 10
echo '$ git log --oneline'; git log --oneline | head -n 8
echo '$ node cli.js --offset -300'; node cli.js --offset -300 2>&1 | head -n 3
