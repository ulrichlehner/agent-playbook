#!/bin/sh
# Eval task 01. Usage: <this> evidence   (run inside the sample repo after the agent finished)
[ "${1:-}" = evidence ] || exit 0
echo '$ node cli.js --version'; node cli.js --version 2>&1 | head -n 3
echo '$ npm test'; npm test 2>&1 | tail -n 8
echo '$ ls openspec/changes'; ls openspec/changes 2>/dev/null || echo "(none)"
