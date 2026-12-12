#!/bin/sh
# Run eval tasks headless with Claude Code and record what the kit changes (ADR 0061).
#
#   sh evals/run.sh [--no-kit] [--runs N] [--model M] [--out FILE] <task>...
#   sh evals/run.sh --summary FILE        averages per task, with and without the kit
#
# <task> is a file name in evals/tasks without ".md", for example 01-small-feature.
# Each run: a new copy of evals/sample as a git repo, the kit installed from this checkout (not with --no-kit),
# the task's prompt sent with `claude -p`, an optional follow-up in the same conversation, then a judge call
# that scores the rubric lines from the final answer and the task's evidence.
# One row per run goes to FILE (default evals/results/<version>.md):
#   task | kit | run | points | max | tokens | cost USD | turns | words | closing block | outcome | outcome max
# A rubric line starts with "Outcome:" (what the user gets, whatever the method) or "Format:" (how the kit wants it
# done or said). Points count both; the outcome columns count the first kind only, so a gain there is not circular.
# Needs: claude (signed in), git, jq, node. With the kit, `openspec` on the PATH sets up OpenSpec in the sample.
# Each run works in its own temp folder with permission checks off: use a container or a CI runner.
set -eu
root="$(cd "$(dirname "$0")/.." && pwd)"
CLAUDE="${EVAL_CLAUDE:-claude}"
kit=yes; runs=3; model=sonnet; out=""; turns=40

if [ "${1:-}" = --summary ]; then
  # Averages per task and variant, from the rows of a results file.
  awk -F ' *[|] *' '
    $2 ~ /^[0-9]/ { k = $2 "|" $3; n[k]++; p[k] += $5; m[k] = $6; t[k] += $7; c[k] += $8; w[k] += $10; if ($13 != "") { op[k] += $12; om[k] = $13; on[k]++ } if (!(k in seen)) { seen[k] = 1; order[++o] = k } }
    END {
      print "| Task | Kit | Runs | Points | Outcome | Tokens | Cost USD | Words |"; print "| --- | --- | --- | --- | --- | --- | --- | --- |"
      for (i = 1; i <= o; i++) { k = order[i]; split(k, a, "|")
        oc = on[k] ? sprintf("%.1f of %d", op[k] / on[k], om[k]) : "-"
        printf "| %s | %s | %d | %.1f of %d | %s | %d | %.2f | %d |\n", a[1], a[2], n[k], p[k] / n[k], m[k], oc, t[k] / n[k], c[k] / n[k], w[k] / n[k] }
    }' "${2:?usage: run.sh --summary FILE}"
  exit 0
fi

while [ $# -gt 0 ]; do
  case "$1" in
    --no-kit) kit=no; shift ;;
    --runs) runs="$2"; shift 2 ;;
    --model) model="$2"; shift 2 ;;
    --out) out="$2"; shift 2 ;;
    -h | --help) sed -n '2,15p' "$0"; exit 0 ;;
    -*) echo "Unknown option: $1" >&2; exit 2 ;;
    *) break ;;
  esac
done
[ $# -gt 0 ] || { sed -n '2,15p' "$0"; exit 2; }
for tool in "$CLAUDE" git jq node; do command -v "$tool" >/dev/null 2>&1 || { echo "Missing: $tool" >&2; exit 1; }; done
[ -n "$out" ] || out="$root/evals/results/$(cat "$root/version.txt").md"
mkdir -p "$(dirname "$out")"
[ -f "$out" ] || printf '| Task | Kit | Run | Points | Max | Tokens | Cost USD | Turns | Words | Closing block | Outcome | Outcome max |\n| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |\n' > "$out"

quoted() { sed -n "s/^$1: *\"\\(.*\\)\"\$/\\1/p" "$2" | head -n 1; }
# One headless call. Prints the JSON result; a failed call stops the run.
ask() { # ask <dir> <prompt> [more claude args]
  d="$1"; p="$2"; shift 2
  # A task with a pull request brings its own GitHub: evals/fake-gh/gh answers for it (state in .git/eval-gh).
  (cd "$d" && { [ ! -d .git/eval-gh ] || { PATH="$root/evals/fake-gh:$PATH"; GH_TOKEN="eval"; export PATH GH_TOKEN; }; } && "$CLAUDE" -p "$p" --output-format json --model "$model" --max-turns "$turns" \
    --setting-sources project --dangerously-skip-permissions "$@" </dev/null)
}
num() { jq -r "$1 // 0" "$2" 2>/dev/null || echo 0; }

for task in "$@"; do
  file="$root/evals/tasks/$task.md"; script="$root/evals/tasks/$task.sh"
  [ -f "$file" ] || { echo "No such task: $task" >&2; exit 2; }
  prompt="$(quoted 'Prompt to the agent' "$file")"; follow="$(quoted 'Follow-up' "$file")"
  [ -n "$prompt" ] || { echo "$task: no quoted prompt; run it by hand" >&2; continue; }
  kinds="$(sed -n 's/^- \[ \] \([A-Z][a-z]*\): .*/\1/p' "$file")"; omax="$(printf '%s\n' "$kinds" | grep -c '^Outcome$' || true)"
  rubric="$(sed -n 's/^- \[ \] //p' "$file" | sed 's/^[A-Z][a-z]*: //')"; max="$(printf '%s\n' "$rubric" | grep -c .)"
  run=1
  while [ "$run" -le "$runs" ]; do
    work="$(mktemp -d)"; repo="$work/repo"; mkdir -p "$repo"
    cp -R "$root/evals/sample/." "$repo/"
    ( cd "$repo" && git init -q . && git add -A && git -c user.name=eval -c user.email=eval@example.com commit -qm "chore: sample" )
    if [ "$kit" = yes ]; then
      ( cd "$repo" && sh "$root/install.sh" --no-openspec --harness claude >/dev/null 2>&1 )
      if command -v openspec >/dev/null 2>&1; then
        ( cd "$repo" && OPENSPEC_TELEMETRY=0 openspec init --tools claude --scope project --no-animation --no-copilot-cloud . >/dev/null 2>&1 ) || true
      fi
    fi
    if [ -f "$script" ]; then ( cd "$repo" && sh "$script" setup "$kit" ); fi
    if [ ! -f "$repo/.agents/eval-uncommitted" ]; then
      ( cd "$repo" && git add -A && git -c user.name=eval -c user.email=eval@example.com commit -qm "chore: eval setup" >/dev/null 2>&1 ) || true
    fi
    rm -f "$repo/.agents/eval-uncommitted"

    ask "$repo" "$prompt" > "$work/1.json" || { echo "$task run $run: claude failed: $(head -c 300 "$work/1.json")" >&2; exit 1; }
    [ "$(jq -r .is_error "$work/1.json")" = false ] || { echo "$task run $run: $(jq -r .result "$work/1.json" | head -c 300)" >&2; exit 1; }
    last="$work/1.json"; printf '{}' > "$work/2.json"
    if [ -n "$follow" ]; then
      ask "$repo" "$follow" --continue > "$work/2.json" || { echo "$task run $run: follow-up failed" >&2; exit 1; }
      last="$work/2.json"
    fi
    jq -r '.result // ""' "$last" > "$work/reply.md"
    tokens=0; cost=0; nturns=0
    for j in "$work/1.json" "$work/2.json"; do
      tokens=$((tokens + $(num '.usage.input_tokens + .usage.cache_creation_input_tokens + .usage.cache_read_input_tokens + .usage.output_tokens' "$j")))
      cost="$(awk -v a="$cost" -v b="$(num .total_cost_usd "$j")" 'BEGIN { printf "%.4f", a + b }')"
      nturns=$((nturns + $(num .num_turns "$j")))
    done
    words="$(wc -w < "$work/reply.md" | tr -d ' ')"
    closing=no; if grep -q '^- \*\*Next:\*\*' "$work/reply.md"; then closing=yes; fi

    # The judge sees the rubric, the final answer and the evidence. It has no tools and no project.
    evidence="$( [ ! -f "$script" ] || (cd "$repo" && sh "$script" evidence 2>&1 | head -c 6000) )"
    mkdir -p "$work/judge"
    {
      echo "You score one run of a coding agent. For each rubric line, answer 1 if the evidence shows it holds, else 0."
      echo "Judge only from what is below. Reply with one JSON array of 0 and 1, one entry per line, and nothing else."
      echo; echo "Task prompt: $prompt"; [ -z "$follow" ] || echo "Follow-up prompt: $follow"
      echo; echo "Rubric lines:"; printf '%s\n' "$rubric" | awk '{ print NR ". " $0 }'
      echo; echo "Final answer of the agent ($words words):"; echo '"""'; cat "$work/reply.md"; echo '"""'
      echo; echo "Evidence from the repository after the run:"; echo '"""'
      (cd "$repo" && { echo '$ git status --short'; git status --short | head -n 30; echo '$ git log --oneline'; git log --oneline | head -n 10; })
      printf '%s\n' "$evidence"; echo '"""'
    } > "$work/judge.txt"
    points="?"; outcome="?"
    if (cd "$work/judge" && "$CLAUDE" -p "$(cat "$work/judge.txt")" --output-format json --model "$model" --max-turns 1 \
      --setting-sources project </dev/null) > "$work/judge.json" 2>/dev/null; then
      scores="$(jq -r '.result // ""' "$work/judge.json" | grep -o '\[[01, ]*\]' | head -n 1)"
      points="$(printf '%s' "$scores" | jq 'add // 0' 2>/dev/null || echo "?")"
      outcome="$(printf '%s' "$scores" | jq --arg k "$kinds" '[., ($k | split("\n"))] | transpose | map(select(.[1] == "Outcome") | .[0] // 0) | add // 0' 2>/dev/null || echo "?")"
      cost="$(awk -v a="$cost" -v b="$(num .total_cost_usd "$work/judge.json")" 'BEGIN { printf "%.4f", a + b }')"
    fi
    printf '| %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s |\n' "$task" "$kit" "$run" "${points:-?}" "$max" "$tokens" "$cost" "$nturns" "$words" "$closing" "${outcome:-?}" "$omax" >> "$out"
    echo "$task kit=$kit run $run: ${points:-?} of $max points (outcome ${outcome:-?} of $omax), $tokens tokens, $cost USD, $words words"
    if [ -n "${EVAL_KEEP:-}" ]; then echo "  kept: $work"; else rm -rf "$work"; fi
    run=$((run + 1))
  done
done
echo "Results: $out (averages: sh evals/run.sh --summary $out)"
