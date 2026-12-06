#!/bin/sh
# Drift checks for the kit (ADR 0057): what a person no longer notices once the kit is large.
#   sh scripts/drift.sh     prints one line per problem; exit 1 if any
# 1. dead references: paths, skills and ADRs that the kit names but that do not exist
# 2. skills that nothing names: no rule, guide or other skill points to them, so agents may never use them
# 3. finished OpenSpec changes (every task done) that are not archived, so openspec/specs/ lags the kit
# 4. one sentence of 8 or more words in two places: say it once and point to it
# shellcheck disable=SC2013,SC2016,SC2020,SC2086 # $docs is a word list of paths without spaces; backticks are literal
set -eu
cd "$(dirname "$0")/.."
fail=0
bad() { printf '%s\n' "$1"; fail=1; }

# Kit text an agent reads. Migrations name removed files on purpose, so they are left out of 1 and 4.
docs=$(find kit/AGENTS.md kit/.agents kit/.github/pull_request_template.md -name '*.md' -not -path '*/migrations/*' | sort)

# Files a project creates itself; the kit names them but does not ship them.
made='docs/design-system.md .agents/status.html .agents/playbook.lock docs/adr/0001-record-architecture-decisions.md'

# 1. Dead references
for p in $(grep -ohE '`\.?(agents|\.agents|\.github|docs|scripts|openspec)/[A-Za-z0-9_./-]+`' $docs | tr -d '`' | sort -u); do
  case "$p" in *NNNN*|*'<'*|*'*'*|*/) continue ;; esac
  case " $made " in *" $p "*) continue ;; esac
  [ -e "kit/$p" ] || [ -e "$p" ] || bad "dead reference: $p ($(grep -lF "\`$p\`" $docs | head -n 1))"
done
for s in $(grep -ohE '`[a-z0-9-]+` skill' $docs | sed 's/`//g; s/ skill//' | sort -u); do
  case "$s" in openspec*) continue ;; esac
  [ -d "kit/.agents/skills/$s" ] || bad "dead reference: the $s skill ($(grep -lF "\`$s\` skill" $docs | head -n 1))"
done
for n in $(grep -ohE 'ADR [0-9]{4}' $docs | cut -c5- | sort -u); do
  ls docs/adr/"$n"-*.md >/dev/null 2>&1 || bad "dead reference: ADR $n ($(grep -l "ADR $n" $docs | head -n 1))"
done

# 2. Skills that nothing names
for d in kit/.agents/skills/*/; do
  s=$(basename "$d")
  others=$(printf '%s\n' "$docs" | grep -v "^$d" || true)
  grep -qE "\`$s\`|^## $s\$" $others || bad "skill nothing names: $s (name it in a rule, a guide or the skill that leads to it)"
done

# 3. Finished OpenSpec changes that are not archived
for t in openspec/changes/*/tasks.md; do
  [ -f "$t" ] || continue
  if grep -q '^ *- \[x\]' "$t" && ! grep -q '^ *- \[ \]' "$t"; then
    bad "finished change not archived: $(basename "$(dirname "$t")") (openspec archive <name> -y in the PR that finishes it)"
  fi
done

# 4. Repeated sentences: lower case, Markdown marks removed, split at . ! ? and line ends.
for f in $docs; do
  sed -e '/^```/,/^```/d' -e '/^---$/,/^---$/d' -e 's/[*`_>|#]//g' -e 's/^ *[-0-9.]* *//' "$f" \
    | tr '.!?' '\n\n\n' | tr '[:upper:]' '[:lower:]' | sed 's/^ *//; s/ *$//' \
    | awk -v f="$f" 'NF >= 8 { print f "\t" $0 }'
done | sort -t "$(printf '\t')" -k2 | awk -F '\t' '
  $2 == prev { if (!shown) printf "repeated sentence: \"%s\" in %s", $2, pf; printf " and %s", $1; shown = 1; next }
  { if (shown) printf "\n"; shown = 0; prev = $2; pf = $1 }
  END { if (shown) printf "\n" }' > "${TMPDIR:-/tmp}/drift.$$"
if [ -s "${TMPDIR:-/tmp}/drift.$$" ]; then cat "${TMPDIR:-/tmp}/drift.$$"; fail=1; fi
rm -f "${TMPDIR:-/tmp}/drift.$$"

exit "$fail"
