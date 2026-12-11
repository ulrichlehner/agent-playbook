#!/bin/sh
# Context footprint of the playbook in an adopting project (ADR 0057): what agents load, in estimated tokens.
# Estimate: bytes / 4, rounded up. Exact counts vary by model; budgets and the trend matter.
#
#   sh scripts/footprint.sh                    print the table
#   sh scripts/footprint.sh --write            write docs/footprint.md
#   sh scripts/footprint.sh --check            budgets, and docs/footprint.md matches the kit (scripts/check.sh)
#   sh scripts/footprint.sh --growth REF BODY  CI: growth of the total since REF needs "Footprint: +N - <reason>" in BODY
# shellcheck disable=SC2016,SC2046 # measure prints five numbers split on purpose; backticks are literal
set -eu
cd "$(dirname "$0")/.."

# Budgets in tokens. Raise one only in a PR that says why (ADR 0057).
B_BLOCK=800      # playbook block in AGENTS.md, every session
B_LIST=1100      # skill list: names and descriptions, every session
B_START=650      # session-start instructions, all branches at once (worst case)
B_REPLY=1050     # communicate skill, loaded for nearly every reply
B_TOTAL=3500     # all of the above
B_SKILL=1500     # any one SKILL.md
B_DESC=200       # characters in one skill description

tok() { echo $((($1 + 3) / 4)); }
bytes() { wc -c < "$1" | tr -d ' '; }
desc() { sed -n '2,10s/^description: //p' "$1" | head -n 1; }

# Skills in the list: kit skills with a SKILL.md, and the OpenSpec skills this repo has installed.
listed() { ls "$1"/kit/.agents/skills/*/SKILL.md "$1"/.agents/skills/openspec*/SKILL.md 2>/dev/null || true; }

# An adopted guide adds its skill to the list: name and description of every guide.md, in tokens.
guides_list() {
  chars=0
  for f in "$1"/kit/.agents/skills/*/guide.md; do
    [ -f "$f" ] || continue
    n=$(basename "$(dirname "$f")"); d=$(desc "$f"); chars=$((chars + ${#n} + ${#d} + 4))
  done
  tok "$chars"
}

# Measure a tree. Prints: block list start reply total
measure() {
  r="$1"
  block=$(tok "$(bytes "$r/kit/AGENTS.md")")
  chars=0
  for f in $(listed "$r"); do
    n=$(basename "$(dirname "$f")"); d=$(desc "$f")
    chars=$((chars + ${#n} + ${#d} + 4))
  done
  list=$(tok "$chars")
  # The literal text of every echo in session-start.sh: what the agent reads when every branch fires.
  start=$(tok "$(sed -n 's/^ *\(\[ .* \] && \)\{0,1\}echo "\(.*\)"$/\2/p' "$r/kit/.agents/scripts/session-start.sh" | wc -c | tr -d ' ')")
  reply=$(tok "$(bytes "$r/kit/.agents/skills/communicate/SKILL.md")")
  echo "$block $list $start $reply $((block + list + start + reply))"
}

table() {
  set -- $(measure .)
  cat <<EOF
# Context footprint

What the playbook loads into an adopting project, in estimated tokens (bytes / 4). Written by \`sh scripts/footprint.sh --write\`; CI fails when it is stale or over budget ([ADR 0057](adr/0057-measured-context-budget.md)). Its git history is the trend.

| Part | When | Tokens | Budget |
| --- | --- | --- | --- |
| Playbook block in \`AGENTS.md\` | every session | $1 | $B_BLOCK |
| Skill list (names and descriptions) | every session | $2 | $B_LIST |
| Session-start instructions (all at once) | session start | $3 | $B_START |
| \`communicate\` skill | nearly every reply | $4 | $B_REPLY |
| **Total** | | **$5** | $B_TOTAL |
| Skill list of all guides, once adopted | every session | $(guides_list .) | |
| **Total with every guide adopted** | | **$(($5 + $(guides_list .)))** | |

The project's own part of \`AGENTS.md\` and its own skills come on top. \`playbook-check.sh\` warns when that part of \`AGENTS.md\` passes 1500 tokens.

## Skills, loaded on use

| Skill | Tokens |
| --- | --- |
EOF
  for f in kit/.agents/skills/*/SKILL.md kit/.agents/skills/*/guide.md; do
    [ -f "$f" ] || continue
    printf '| %s | %s |\n' "$(basename "$(dirname "$f")")" "$(tok "$(bytes "$f")")"
  done
  printf '\nBudget per skill: %s tokens. Guide skills (`guide.md`) are listed only once the project adopts the guide.\n' "$B_SKILL"
  cat <<'EOF2'

## A whole task

The table above is what loads. This is what a task costs from start to finish, measured by `sh evals/run.sh` at 0.47.0 (3 runs each, `evals/results/0.47.0.md`).

| Task | Tokens with the kit | Without | Points with the kit | Without |
| --- | --- | --- | --- | --- |
| Small feature | 525k | 118k | 4.7 of 5 | 1.3 of 5 |
| Bug fix | 501k | 152k | 2.3 of 5 | 1.0 of 5 |
| Port plan | 296k | 176k | 3.7 of 5 | 1.0 of 5 |

A small feature costs about 4.4 times the tokens with the kit, and scores 4.7 against 1.3. Most tokens are cache reads over more turns.
EOF2
}

check() {
  fail=0
  set -- $(measure .)
  over() { if [ "$2" -gt "$3" ]; then echo "footprint: $1 is $2 tokens, over its budget of $3"; fail=1; fi; }
  over "the playbook block (kit/AGENTS.md)" "$1" "$B_BLOCK"
  over "the skill list" "$2" "$B_LIST"
  over "the session-start text" "$3" "$B_START"
  over "the communicate skill" "$4" "$B_REPLY"
  over "the total" "$5" "$B_TOTAL"
  for f in kit/.agents/skills/*/SKILL.md kit/.agents/skills/*/guide.md; do
    [ -f "$f" ] || continue
    over "$f" "$(tok "$(bytes "$f")")" "$B_SKILL"
    d=$(desc "$f")
    if [ "${#d}" -gt "$B_DESC" ]; then echo "footprint: $f description is ${#d} characters, over $B_DESC"; fail=1; fi
  done
  if ! table | cmp -s - docs/footprint.md; then
    echo "footprint: docs/footprint.md is stale. Run: sh scripts/footprint.sh --write"; fail=1
  fi
  return "$fail"
}

growth() {
  ref="$1"; body="$2"
  base=$(mktemp -d); trap 'rm -rf "$base"' EXIT
  git archive "$ref" kit .agents/skills 2>/dev/null | tar -xf - -C "$base"
  [ -f "$base/kit/AGENTS.md" ] || { echo "footprint: no kit in $ref, skipped"; return 0; }
  old=$(measure "$base" | cut -d' ' -f5); new=$(measure . | cut -d' ' -f5)
  if [ "$new" -le "$old" ]; then echo "footprint: $old -> $new tokens"; return 0; fi
  if printf '%s\n' "$body" | grep -Eq '^(- )?(\*\*)?Footprint:(\*\*)? \+[0-9]+ - .{10,}'; then
    echo "footprint: $old -> $new tokens (+$((new - old))), reason given"; return 0
  fi
  echo "footprint: this PR adds $((new - old)) tokens to what every session loads ($old -> $new)."
  echo "Trim it, or add a line to the PR body: Footprint: +$((new - old)) - <why it is worth it>"
  return 1
}

case "${1:-}" in
  "") table ;;
  --write) table > docs/footprint.md; echo "wrote docs/footprint.md" ;;
  --check) check ;;
  --growth) growth "$2" "${3:-}" ;;
  *) echo "usage: sh scripts/footprint.sh [--write | --check | --growth REF BODY]" >&2; exit 2 ;;
esac
