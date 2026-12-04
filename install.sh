#!/bin/sh
# agent-playbook installer. Installs or updates the playbook in the current directory.
#
#   curl -fsSL https://raw.githubusercontent.com/ulrichlehner/agent-playbook/main/install.sh | sh
#
# Options (all optional):
#   --harness claude,codex,opencode   Harnesses to set up. Default: detect, or all if none found.
#   --no-openspec                     Do not run `openspec init`.
#   --skip-workflows                  Do not add or update files in .github/workflows (for bot updates:
#                                     the Actions token may not change workflow files).
#   --help                            Show this help.
#
# Environment: AGENT_PLAYBOOK_REPO (default ulrichlehner/agent-playbook), AGENT_PLAYBOOK_REF (default main).
#
# Managed files (listed in .agents/playbook.lock) are always replaced with the playbook version (ADR 0028).
# Put project rules outside the playbook block in AGENTS.md, or in your own skills. Hand edits are reported.

set -eu

REPO="${AGENT_PLAYBOOK_REPO:-ulrichlehner/agent-playbook}"
REF="${AGENT_PLAYBOOK_REF:-main}"
TARGET="$(pwd)"
HARNESSES=""
RUN_OPENSPEC=1
SKIP_WORKFLOWS=0

while [ $# -gt 0 ]; do
  case "$1" in
    --harness) HARNESSES="$(printf '%s' "${2:-}" | tr ',' ' ')"; shift 2 ;;
    --harness=*) HARNESSES="$(printf '%s' "${1#*=}" | tr ',' ' ')"; shift ;;
    --no-openspec) RUN_OPENSPEC=0; shift ;;
    --skip-workflows) SKIP_WORKFLOWS=1; shift ;;
    -h|--help) sed -n '2,15p' "$0" 2>/dev/null || echo "See https://github.com/$REPO"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done

say() { printf '%s\n' "$*"; }
ADDED=""; UPDATED=""; REPLACED=""; NOTES=""; SKIPPED=""; LAUNCHER="./agent"
add_to() { eval "$1=\"\${$1}  - $2
\""; }

# ---------- 1. Find the kit (local checkout or download) ----------
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT INT TERM
SCRIPT_DIR="$(cd "$(dirname "$0")" 2>/dev/null && pwd || echo "")"
if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/kit/AGENTS.md" ]; then
  SRC="$SCRIPT_DIR"
  VERSION="$(cat "$SRC/version.txt" 2>/dev/null || echo local)"
else
  command -v curl >/dev/null 2>&1 || { echo "curl is required" >&2; exit 1; }
  curl -fsSL "https://codeload.github.com/$REPO/tar.gz/$REF" | tar -xz -C "$TMP"
  SRC="$(find "$TMP" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  VERSION="$(cat "$SRC/version.txt" 2>/dev/null || echo "$REF")"
fi
KIT="$SRC/kit"
[ -f "$KIT/AGENTS.md" ] || { echo "Kit not found in $SRC" >&2; exit 1; }

# ---------- 2. Helpers ----------
sha() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d' ' -f1
  else shasum -a 256 "$1" | cut -d' ' -f1; fi
}
LOCK="$TARGET/.agents/playbook.lock"
NEWLOCK="$TMP/playbook.lock"
: > "$NEWLOCK"
locked_sha() { [ -f "$LOCK" ] && awk -v p="$1" '$2==p {print $1}' "$LOCK" || true; }

# install_file <source file> <path relative to target>
# Copies if missing, else replaces. A hand edit (file differs from the lock) is replaced too, and reported.
install_file() {
  src="$1"; rel="$2"; dest="$TARGET/$rel"
  # The launcher name can collide with a project folder called "agent": then install it as agent.sh.
  if [ "$rel" = "agent" ] && [ -d "$dest" ]; then
    rel="agent.sh"; dest="$TARGET/$rel"; LAUNCHER="./agent.sh"
    add_to NOTES "A folder named agent exists, so the launcher is ./agent.sh"
  fi
  if [ "$SKIP_WORKFLOWS" -eq 1 ]; then
    case "$rel" in .github/workflows/*)
      if [ ! -e "$dest" ] || ! cmp -s "$src" "$dest"; then
        add_to SKIPPED "$rel"
        old="$(locked_sha "$rel")"; [ -n "$old" ] && printf '%s %s\n' "$old" "$rel" >> "$NEWLOCK"
        return 0
      fi ;;
    esac
  fi
  mkdir -p "$(dirname "$dest")"
  if [ ! -e "$dest" ]; then
    cp "$src" "$dest"; add_to ADDED "$rel"
  elif cmp -s "$src" "$dest"; then
    :
  elif [ "$(locked_sha "$rel")" = "$(sha "$dest")" ]; then
    cp "$src" "$dest"; add_to UPDATED "$rel"
  else
    cp "$src" "$dest"; add_to REPLACED "$rel"
  fi
  printf '%s %s\n' "$(sha "$dest")" "$rel" >> "$NEWLOCK"
}

# install_once <source file> <rel>: user-owned file, only created if missing.
install_once() {
  [ -e "$TARGET/$2" ] && return 0
  mkdir -p "$(dirname "$TARGET/$2")"; cp "$1" "$TARGET/$2"; add_to ADDED "$2"
}

# ---------- 3. Detect harnesses ----------
# An update keeps the harnesses of the last install.
[ -z "$HARNESSES" ] && [ -f "$LOCK" ] && HARNESSES="$(awk '$1=="harness" {$1=""; print}' "$LOCK")"
if [ -z "$HARNESSES" ]; then
  { [ -d "$TARGET/.claude" ] || command -v claude >/dev/null 2>&1; } && HARNESSES="$HARNESSES claude"
  { [ -d "$TARGET/.codex" ] || command -v codex >/dev/null 2>&1; } && HARNESSES="$HARNESSES codex"
  { [ -d "$TARGET/.opencode" ] || command -v opencode >/dev/null 2>&1; } && HARNESSES="$HARNESSES opencode"
  [ -z "$HARNESSES" ] && HARNESSES="claude codex opencode"
fi
has() { case " $HARNESSES " in *" $1 "*) return 0 ;; esac; return 1; }

# ---------- 4. Kit files ----------
USER_OWNED=".claude/settings.json .agents/STATUS.md .agents/glossary.md .agents/models.yaml .devcontainer/devcontainer.json .github/pull_request_template.md"
( cd "$KIT" && find . -type f ! -name AGENTS.md ! -name CLAUDE.md | sed 's|^\./||' | sort ) > "$TMP/files"
while IFS= read -r rel; do
  case " $USER_OWNED " in
    *" $rel "*) install_once "$KIT/$rel" "$rel" ;;
    *) install_file "$KIT/$rel" "$rel" ;;
  esac
done < "$TMP/files"
chmod +x "$TARGET/${LAUNCHER#./}" 2>/dev/null || true

# The session-start tidy hook lives in .claude/settings.json. Merge it into an existing file.
SETTINGS="$TARGET/.claude/settings.json"
if has claude && [ -f "$SETTINGS" ] && ! grep -q 'git-hygiene/tidy.sh' "$SETTINGS"; then
  if command -v jq >/dev/null 2>&1 && jq -s '.[0] * {hooks: ((.[0].hooks // {}) + {SessionStart: ((.[0].hooks.SessionStart // []) + .[1].hooks.SessionStart)})}' \
      "$SETTINGS" "$KIT/.claude/settings.json" > "$TMP/settings.json" 2>/dev/null; then
    cp "$TMP/settings.json" "$SETTINGS"; add_to UPDATED ".claude/settings.json (session-start hook added)"
  fi  # Without jq, AGENTS.md rule 12 runs tidy at session start instead.
fi

# ---------- 5. AGENTS.md block and CLAUDE.md pointer ----------
START='<!-- agent-playbook:start'; END='<!-- agent-playbook:end -->'
if [ ! -e "$TARGET/AGENTS.md" ]; then
  cp "$KIT/AGENTS.md" "$TARGET/AGENTS.md"; add_to ADDED "AGENTS.md"
elif grep -q "$START" "$TARGET/AGENTS.md"; then
  awk -v s="$START" -v e="$END" -v kit="$KIT/AGENTS.md" '
    index($0, s) == 1 { while ((getline line < kit) > 0) print line; skip = 1; next }
    skip && index($0, e) == 1 { skip = 0; next }
    !skip { print }' "$TARGET/AGENTS.md" > "$TMP/AGENTS.md"
  if ! cmp -s "$TMP/AGENTS.md" "$TARGET/AGENTS.md"; then
    cp "$TMP/AGENTS.md" "$TARGET/AGENTS.md"; add_to UPDATED "AGENTS.md (playbook block)"
  fi
else
  { printf '\n'; cat "$KIT/AGENTS.md"; } >> "$TARGET/AGENTS.md"; add_to UPDATED "AGENTS.md (playbook block appended)"
fi

if has claude; then
  if [ ! -e "$TARGET/CLAUDE.md" ]; then
    cp "$KIT/CLAUDE.md" "$TARGET/CLAUDE.md"; add_to ADDED "CLAUDE.md"
  elif ! grep -qx '@AGENTS.md' "$TARGET/CLAUDE.md"; then
    printf '\n@AGENTS.md\n' >> "$TARGET/CLAUDE.md"; add_to UPDATED "CLAUDE.md (@AGENTS.md import appended)"
  fi
fi

# ---------- 6. OpenSpec (runs inside the sandbox; nothing is installed on the host) ----------
if [ "$RUN_OPENSPEC" -eq 1 ] && [ ! -d "$TARGET/openspec" ]; then
  tools="$(printf '%s' "$HARNESSES" | sed 's/^ *//; s/ *$//; s/  */,/g')"
  init_args="init --tools $tools --scope project --no-animation --no-copilot-cloud ."
  if AGENT_NO_INSTALL=1 "$TARGET/${LAUNCHER#./}" doctor >/dev/null 2>&1; then
    say "Setting up OpenSpec in the sandbox (first run builds the image, a few minutes)"
    # shellcheck disable=SC2086
    if (cd "$TARGET" && AGENT_NO_INSTALL=1 "$LAUNCHER" openspec $init_args </dev/null >"$TMP/openspec.log" 2>&1); then
      add_to ADDED "openspec/ (OpenSpec $tools setup)"
    else
      add_to NOTES "OpenSpec setup failed (log: run it again with ./agent openspec $init_args)"
    fi
  elif command -v openspec >/dev/null 2>&1; then
    # shellcheck disable=SC2086
    if (cd "$TARGET" && OPENSPEC_TELEMETRY=0 openspec $init_args >"$TMP/openspec.log" 2>&1); then
      add_to ADDED "openspec/ (OpenSpec $tools setup, host openspec)"
    else
      add_to NOTES "OpenSpec init failed. Run: ./agent openspec $init_args"
    fi
  else
    add_to NOTES "No container runtime yet. Run ./agent once to set it up, then: ./agent openspec $init_args"
  fi
fi

# ---------- 7. Harness adapters ----------
model_for() { awk -F': *' -v k="$1.$2" '$1==k {print $2}' "$TARGET/.agents/models.yaml" | tr -d '\r'; }
field() { awk -v f="$1" 'NR==1 && $0=="---" {fm=1; next} fm && $0=="---" {exit} fm && index($0, f": ")==1 {print substr($0, length(f)+3)}' "$2"; }
body() { awk 'NR==1 && $0=="---" {fm=1; next} fm==1 && $0=="---" {fm=2; next} fm!=1 {print}' "$1"; }

for role in "$TARGET"/.agents/roles/*.md; do
  [ -f "$role" ] || continue
  name="$(field name "$role")"; desc="$(field description "$role")"
  tier="$(field tier "$role")"; access="$(field access "$role")"
  note="<!-- Generated by agent-playbook from .agents/roles/$name.md and .agents/models.yaml. Edit those, then re-run the installer. -->"
  if has claude; then
    model="$(model_for claude "$tier")"
    {
      printf -- '---\nname: %s\ndescription: %s\n' "$name" "$desc"
      [ -n "$model" ] && printf 'model: %s\n' "$model"
      [ "$access" = "read" ] && printf 'tools: Read, Grep, Glob, Bash\n'
      printf -- '---\n%s\n' "$note"; body "$role"
    } > "$TMP/claude-$name.md"
    install_file "$TMP/claude-$name.md" ".claude/agents/$name.md"
  fi
  if has opencode; then
    model="$(model_for opencode "$tier")"
    {
      printf -- '---\ndescription: %s\nmode: subagent\n' "$desc"
      [ -n "$model" ] && printf 'model: %s\n' "$model"
      printf -- '---\n%s\n' "$note"; body "$role"
    } > "$TMP/opencode-$name.md"
    install_file "$TMP/opencode-$name.md" ".opencode/agents/$name.md"
  fi
done

# Claude Code reads skills from .claude/skills only: link each skill from .agents/skills.
if has claude; then
  mkdir -p "$TARGET/.claude/skills"
  for dir in "$TARGET"/.agents/skills/*/; do
    [ -f "$dir/SKILL.md" ] || continue
    s="$(basename "$dir")"
    if [ ! -e "$TARGET/.claude/skills/$s" ]; then
      ln -s "../../.agents/skills/$s" "$TARGET/.claude/skills/$s"; add_to ADDED ".claude/skills/$s (link)"
    fi
  done
fi

# ---------- 8. Offer the GitHub repo standard (interactive terminals only) ----------
SETUP_HINT=""
if git -C "$TARGET" remote get-url origin 2>/dev/null | grep -q 'github\.com'; then
  SETUP_HINT="Optional: run ./agent github-setup to apply the GitHub repo standard (squash merge, ruleset, Actions)."
  if ( : < /dev/tty > /dev/tty ) 2>/dev/null; then
    printf 'Apply the GitHub repo standard now (squash merge, ruleset, Actions)? Runs ./agent github-setup. [y/N] ' > /dev/tty
    read -r answer < /dev/tty || answer=""
    case "$answer" in
      y|Y|yes) (cd "$TARGET" && ./agent github-setup < /dev/tty > /dev/tty 2>&1) && SETUP_HINT="" ;;
    esac
  fi
fi

# ---------- 9. Lock and report ----------
# The last applied migration survives updates (ADR 0030). A new install starts at none: all migrations are pending.
MIGRATED="$(awk '$1=="migrated" {print $2}' "$LOCK" 2>/dev/null || true)"
{
  printf 'version %s\n' "$VERSION"; printf 'harness %s\n' "$(printf '%s' "$HARNESSES" | sed 's/^ *//')"
  [ -n "$MIGRATED" ] && printf 'migrated %s\n' "$MIGRATED"
  sort -k2 "$NEWLOCK"
} > "$LOCK"
PENDING="$(cd "$TARGET" && sh .agents/skills/migrate/migrate.sh | wc -l | tr -d ' ')"

say ""
say "agent-playbook $VERSION installed for: $(printf '%s' "$HARNESSES" | sed 's/^ *//')"
[ -n "$ADDED" ] && { say "Added:"; printf '%s' "$ADDED"; }
[ -n "$UPDATED" ] && { say "Updated:"; printf '%s' "$UPDATED"; }
[ -n "$NOTES" ] && { say "Notes:"; printf '%s' "$NOTES"; }
[ -n "$SKIPPED" ] && { say "Skipped workflow files (update them with a normal install):"; printf '%s' "$SKIPPED"; }
say "---"
if [ -n "$REPLACED" ]; then
  say "Replaced hand edits in playbook files (see 'git diff'). Move project rules above the playbook block in AGENTS.md or into your own skill:"; printf '%s' "$REPLACED"
fi
say "Needs you: nothing."
[ "$PENDING" -gt 0 ] && say "Migrations: $PENDING pending. Your agent applies them in its next session, in their own PR."
[ -n "$SETUP_HINT" ] && say "$SETUP_HINT"
say "Next: review with 'git diff', commit, then run ./agent to start Claude Code in the sandbox (./agent codex, ./agent opencode). Ask it: \"where are we?\""
