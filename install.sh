#!/bin/sh
# agent-playbook installer. Installs or updates the playbook in the current directory.
#
#   curl -fsSL https://raw.githubusercontent.com/ulrichlehner/agent-playbook/main/install.sh | sh
#
# Options (all optional):
#   --harness claude,codex,opencode   Harnesses to set up. Default: the ones the project has files for, else claude.
#   --no-openspec                     Do not run `openspec init` (first install) or `openspec update`.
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
ADDED=""; UPDATED=""; REMOVED=""; REPLACED=""; NOTES=""; SKIPPED=""; LAUNCHER="./agent"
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
VERSION="${VERSION#agent-playbook-}"; VERSION="${VERSION#v}"  # the lock records a plain version, e.g. 0.19.0
KIT="$SRC/kit"
[ -f "$KIT/AGENTS.md" ] || { echo "Kit not found in $SRC" >&2; exit 1; }

# ---------- 2. Helpers ----------
sha() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d' ' -f1
  else shasum -a 256 "$1" | cut -d' ' -f1; fi
}
LOCK="$TARGET/.agents/playbook.lock"
FIRST_INSTALL=1; [ -f "$LOCK" ] && FIRST_INSTALL=0
NEWLOCK="$TMP/playbook.lock"
: > "$NEWLOCK"
locked_sha() { [ -f "$LOCK" ] && awk -v p="$1" '$2==p {print $1}' "$LOCK" || true; }

# put <src> <dest>: replace atomically. A script that runs the installer (playbook-update.sh) may be the file
# being replaced; an in-place copy would change it under the running shell.
put() { cp "$1" "$2.playbook-tmp" && mv -f "$2.playbook-tmp" "$2"; }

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
    put "$src" "$dest"; add_to ADDED "$rel"
  elif cmp -s "$src" "$dest"; then
    :
  elif [ "$(locked_sha "$rel")" = "$(sha "$dest")" ]; then
    put "$src" "$dest"; add_to UPDATED "$rel"
  else
    put "$src" "$dest"; add_to REPLACED "$rel"
  fi
  printf '%s %s\n' "$(sha "$dest")" "$rel" >> "$NEWLOCK"
}

# install_once <source file> <rel>: user-owned file, only created if missing.
install_once() {
  [ -e "$TARGET/$2" ] && return 0
  mkdir -p "$(dirname "$TARGET/$2")"; cp "$1" "$TARGET/$2"; add_to ADDED "$2"
  # Editors list the dev container by its name (Zed: "folder (name)", VS Code: "Dev Container: name").
  # Name it after the project, so the containers of several projects can be told apart.
  if [ "$2" = ".devcontainer/devcontainer.json" ]; then
    pname="$(basename "$TARGET" | tr -cd 'A-Za-z0-9._-')"
    if [ -n "$pname" ]; then sed "s/^  \"name\": \"dev\",/  \"name\": \"$pname\",/" "$TARGET/$2" > "$TMP/devjson" && cp "$TMP/devjson" "$TARGET/$2"; fi
  fi
}

# ---------- 3. Detect harnesses ----------
# An update keeps the harnesses of the last install.
[ -z "$HARNESSES" ] && [ -f "$LOCK" ] && HARNESSES="$(awk '$1=="harness" {$1=""; print}' "$LOCK")"
if [ -z "$HARNESSES" ]; then
  # Only what the project already uses. A tool on the PATH says nothing: the dev container has all three.
  [ -d "$TARGET/.claude" ] && HARNESSES="$HARNESSES claude"
  [ -d "$TARGET/.codex" ] && HARNESSES="$HARNESSES codex"
  [ -d "$TARGET/.opencode" ] && HARNESSES="$HARNESSES opencode"
  [ -z "$HARNESSES" ] && HARNESSES="claude"
fi
has() { case " $HARNESSES " in *" $1 "*) return 0 ;; esac; return 1; }

# ---------- 4. Kit files ----------
USER_OWNED=".claude/settings.json .codex/hooks.json .codex/config.toml .agents/STATUS.md .agents/glossary.md .devcontainer/devcontainer.json .devcontainer/Dockerfile .github/pull_request_template.md .github/dependabot.yml"
# Guide files (ADR 0061): a guide may bring workflows ("files:" in guides.md). They are installed only where the
# guide is wanted or adopted, or where one of them is already there (an install from before guides owned files).
GUIDE_SKIP=""
awk '/^## / {n = substr($0, 4)} /^files: / {print n, substr($0, 8)}' "$KIT/.agents/guides.md" > "$TMP/guidefiles"
while read -r gname gfiles; do
  gstate="$(awk -v n="$gname" '$1=="guide" && $2==n {print $3}' "$LOCK" 2>/dev/null | tail -n 1)"
  gon=0
  case "$gstate" in
    adopted|wanted) gon=1 ;;
    declined) ;;
    *) for gf in $gfiles; do if [ -e "$TARGET/$gf" ]; then gon=1; fi; done ;;
  esac
  [ "$gon" -eq 1 ] || GUIDE_SKIP="$GUIDE_SKIP $gfiles"
done < "$TMP/guidefiles"
( cd "$KIT" && find . -type f ! -name AGENTS.md ! -name CLAUDE.md | sed 's|^\./||' | sort ) > "$TMP/files"
while IFS= read -r rel; do
  case "$rel" in .codex/*) has codex || continue ;; esac
  case " $GUIDE_SKIP " in *" $rel "*) continue ;; esac
  case " $USER_OWNED " in
    *" $rel "*) install_once "$KIT/$rel" "$rel" ;;
    *) install_file "$KIT/$rel" "$rel" ;;
  esac
done < "$TMP/files"
chmod +x "$TARGET/${LAUNCHER#./}" 2>/dev/null || true

# The dev container starts FROM the playbook image of this version (ADR 0035). Updates change only that tag.
DEVFILE="$TARGET/.devcontainer/Dockerfile"
# The image was named agent-playbook-sandbox before v0.17.0 (ADR 0037): rename it too.
if [ -f "$DEVFILE" ] && grep -Eq '^FROM ghcr.io/ulrichlehner/agent-playbook(-sandbox|/devcontainer):' "$DEVFILE"; then
  sed -E "s#^FROM ghcr.io/ulrichlehner/agent-playbook(-sandbox|/devcontainer):.*#FROM ghcr.io/ulrichlehner/agent-playbook/devcontainer:$VERSION#" "$DEVFILE" > "$TMP/devfile"
  if ! cmp -s "$TMP/devfile" "$DEVFILE"; then put "$TMP/devfile" "$DEVFILE"; add_to UPDATED ".devcontainer/Dockerfile (image $VERSION)"; fi
fi

# The session-start hook (tidy, what to tell the user) lives in .claude/settings.json. Merge it into an existing file.
# Older installs ran tidy.sh only: point it at session-start.sh, which also runs tidy.
SETTINGS="$TARGET/.claude/settings.json"
if has claude && [ -f "$SETTINGS" ] && grep -q 'git-hygiene/tidy.sh' "$SETTINGS"; then
  sed 's#\.agents/skills/git-hygiene/tidy\.sh\\" --quiet#.agents/scripts/session-start.sh\\"#' "$SETTINGS" > "$TMP/settings.json"
  if ! cmp -s "$TMP/settings.json" "$SETTINGS"; then
    cp "$TMP/settings.json" "$SETTINGS"; add_to UPDATED ".claude/settings.json (session-start hook)"
  fi
fi
if has claude && [ -f "$SETTINGS" ] && ! grep -q 'scripts/session-start.sh' "$SETTINGS"; then
  if command -v jq >/dev/null 2>&1 && jq -s '.[0] * {hooks: ((.[0].hooks // {}) + {SessionStart: ((.[0].hooks.SessionStart // []) + .[1].hooks.SessionStart)})}' \
      "$SETTINGS" "$KIT/.claude/settings.json" > "$TMP/settings.json" 2>/dev/null; then
    cp "$TMP/settings.json" "$SETTINGS"; add_to UPDATED ".claude/settings.json (session-start hook added)"
  fi  # Without jq, AGENTS.md rule 12 runs session-start.sh instead.
fi
# The after-push hook (keep the open PR current) is a PostToolUse entry. Merge it the same way.
if has claude && [ -f "$SETTINGS" ] && ! grep -q 'scripts/after-push.sh' "$SETTINGS"; then
  if command -v jq >/dev/null 2>&1 && jq -s '.[0] * {hooks: ((.[0].hooks // {}) + {PostToolUse: ((.[0].hooks.PostToolUse // []) + .[1].hooks.PostToolUse)})}' \
      "$SETTINGS" "$KIT/.claude/settings.json" > "$TMP/settings.json" 2>/dev/null; then
    cp "$TMP/settings.json" "$SETTINGS"; add_to UPDATED ".claude/settings.json (after-push hook added)"
  fi  # Without jq, the pr skill's rule 11 still asks for it.
fi
# The before-stop hook (no turn ends on a red PR) is a Stop entry. Merge it the same way.
if has claude && [ -f "$SETTINGS" ] && ! grep -q 'scripts/before-stop.sh' "$SETTINGS"; then
  if command -v jq >/dev/null 2>&1 && jq -s '.[0] * {hooks: ((.[0].hooks // {}) + {Stop: ((.[0].hooks.Stop // []) + .[1].hooks.Stop)})}' \
      "$SETTINGS" "$KIT/.claude/settings.json" > "$TMP/settings.json" 2>/dev/null; then
    cp "$TMP/settings.json" "$SETTINGS"; add_to UPDATED ".claude/settings.json (before-stop hook added)"
  fi  # Without jq, session start still lists red PRs.
fi

# Codex reads the same hooks from .codex/hooks.json (trusted projects). Merge the kit hooks it lacks.
CODEX_HOOKS="$TARGET/.codex/hooks.json"
if has codex && [ -f "$CODEX_HOOKS" ]; then
  for hook in SessionStart:session-start.sh PostToolUse:after-push.sh Stop:before-stop.sh; do
    event="${hook%%:*}"; script="${hook#*:}"
    grep -q "scripts/$script" "$CODEX_HOOKS" && continue
    if command -v jq >/dev/null 2>&1 && jq -s --arg e "$event" '.[0] * {hooks: ((.[0].hooks // {}) + {($e): ((.[0].hooks[$e] // []) + .[1].hooks[$e])})}' \
        "$CODEX_HOOKS" "$KIT/.codex/hooks.json" > "$TMP/hooks.json" 2>/dev/null; then
      cp "$TMP/hooks.json" "$CODEX_HOOKS"; add_to UPDATED ".codex/hooks.json ($script hook added)"
    fi
  done
fi
# Codex 0.176 and later hide skill descriptions unless a config says otherwise. Add the setting to an existing file.
CODEX_CONFIG="$TARGET/.codex/config.toml"
if has codex && [ -f "$CODEX_CONFIG" ] && ! grep -q '^[[:space:]]*omit_skill_descriptions[[:space:]]*=' "$CODEX_CONFIG"; then
  if grep -q '^[[:space:]]*\[features\]' "$CODEX_CONFIG"; then
    awk '{print} /^[[:space:]]*\[features\]/ && !d {print "omit_skill_descriptions = false"; d=1}' "$CODEX_CONFIG" > "$TMP/config.toml"
  else
    { cat "$CODEX_CONFIG"; printf '\n[features]\nomit_skill_descriptions = false\n'; } > "$TMP/config.toml"
  fi
  cp "$TMP/config.toml" "$CODEX_CONFIG"; add_to UPDATED ".codex/config.toml (skill descriptions shown)"
fi
CODEX_TRUST=0
case "$ADDED$UPDATED" in *.codex/hooks.json*) CODEX_TRUST=1 ;; esac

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

# Files the desktop leaves in a project: macOS Finder writes .DS_Store into every folder it opens, and a Linux file
# manager (also an editor's "move to trash" inside the dev container) moves deleted files into .Trash-<uid>/ at the
# project root. Also .env: the git-ignored place for a project's local secrets and settings (dev-tooling skill).
# Make sure the project ignores all three. The user's global excludes do not count, since other clones lack
# them. A line for the pattern of any kind (even a negation) is kept as is.
GITIGNORE="$TARGET/.gitignore"
ignore_line() {  # ignore_line <line> <regex of existing lines> <sample path>
  if ! { [ -f "$GITIGNORE" ] && grep -Eq "$2" "$GITIGNORE"; } \
    && ! git -C "$TARGET" -c core.excludesFile=/dev/null check-ignore -q --no-index "$3" 2>/dev/null; then
    if [ -s "$GITIGNORE" ]; then
      [ -n "$(tail -c 1 "$GITIGNORE")" ] && printf '\n' >> "$GITIGNORE"
      printf '%s\n' "$1" >> "$GITIGNORE"; add_to UPDATED ".gitignore ($1)"
    else
      printf '%s\n' "$1" >> "$GITIGNORE"; add_to ADDED ".gitignore ($1)"
    fi
  fi
}
ignore_line '.DS_Store' '^!?(\*\*)?/?\.DS_Store/?[[:space:]]*$' .DS_Store
ignore_line '.Trash-*/' '^!?(\*\*)?/?\.Trash-' .Trash-1000/files/x
ignore_line '.env' '^!?(\*\*)?/?\.env/?[[:space:]]*$' .env

# ---------- 6. OpenSpec (runs inside the sandbox; nothing is installed on the host) ----------
# A first install sets OpenSpec up. An update refreshes the files OpenSpec generated (its skills), so they match
# the sandbox's OpenSpec after a version bump; an update never adds OpenSpec to a project without it.
if [ "$RUN_OPENSPEC" -eq 1 ] && [ -d "$TARGET/openspec" ] && [ -f "$TARGET/.agents/skills/.openspec-target" ]; then
  if AGENT_NO_INSTALL=1 "$TARGET/${LAUNCHER#./}" doctor >/dev/null 2>&1; then
    say "Refreshing the OpenSpec skills in the sandbox (rebuilds the image after a tool update, a few minutes)"
    before="$(git -C "$TARGET" status --porcelain -- .agents .claude .codex .opencode 2>/dev/null || true)"
    if (cd "$TARGET" && AGENT_NO_INSTALL=1 "$LAUNCHER" openspec update . </dev/null >"$TMP/openspec.log" 2>&1); then
      after="$(git -C "$TARGET" status --porcelain -- .agents .claude .codex .opencode 2>/dev/null || true)"
      [ "$before" = "$after" ] || add_to UPDATED "OpenSpec skills (openspec update)"
    else
      add_to NOTES "OpenSpec refresh failed (log: run it again with ./agent openspec update)"
    fi
  else
    add_to NOTES "No container runtime: OpenSpec skills not refreshed. Run ./agent openspec update"
  fi
elif [ "$RUN_OPENSPEC" -eq 1 ] && [ "$FIRST_INSTALL" -eq 1 ] && [ ! -d "$TARGET/openspec" ]; then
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
  else
    add_to NOTES "No container runtime yet. Run ./agent once to set it up, then: ./agent openspec $init_args"
  fi
fi

# ---------- 7. Skill links, and removal of old playbook files ----------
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

# A managed file from the last install that the kit no longer has is removed (ADR 0032). Then dangling skill links.
if [ -f "$LOCK" ]; then
  awk 'length($1) == 64 {print $2}' "$LOCK" | while IFS= read -r rel; do
    if [ -n "$rel" ] && ! awk -v p="$rel" '$2==p {f=1} END {exit !f}' "$NEWLOCK" && [ -f "$TARGET/$rel" ]; then
      rm -f "$TARGET/$rel"; rmdir -p "$(dirname "$TARGET/$rel")" 2>/dev/null || true; echo "$rel"
    fi
  done > "$TMP/removed"
  while IFS= read -r rel; do add_to REMOVED "$rel"; done < "$TMP/removed"
fi
for link in "$TARGET"/.claude/skills/*; do
  if [ -L "$link" ] && [ ! -e "$link" ]; then rm -f "$link"; add_to REMOVED ".claude/skills/$(basename "$link") (link)"; fi
done
# Guides: only an adopted guide is a skill (SKILL.md links to guide.md), so the skill list stays short (ADR 0057).
(cd "$TARGET" && sh .agents/scripts/guides.sh --link) || true


# ---------- 9. Lock and report ----------
# The guide choices, a dismissed GitHub setup and its upstream-merges answer survive updates (ADR 0047).
# A new install starts with all guides open.
# A "migrated" line of an older install is dropped (ADR 0061).
GUIDES="$(awk '$1=="guide"' "$LOCK" 2>/dev/null | sort -k2,2 || true)"
GHDISMISS="$({ awk '$1=="github-setup" && $2=="dismissed"' "$LOCK" | tail -n 1
  awk '$1=="github-setup" && $2=="upstream-merges"' "$LOCK" | tail -n 1; } 2>/dev/null || true)"
# "offer-until <time>": session start offers undecided guides until then. "steps <version>": the project came from
# that version and the steps of .agents/UPDATING.md for newer ones are not done yet; session start asks until they are.
OFFER="$(awk '$1=="offer-until"' "$LOCK" 2>/dev/null | tail -n 1 || true)"
OLDVER="$(awk '$1=="version" {print $2}' "$LOCK" 2>/dev/null | head -n 1 || true)"
STEPS="$(awk '$1=="steps"' "$LOCK" 2>/dev/null | head -n 1 || true)"
# Not in the playbook's own repo, which installs its kit from source.
if [ -z "$STEPS" ] && [ ! -f "$TARGET/kit/AGENTS.md" ] && [ -n "$OLDVER" ] && [ "$OLDVER" != "$VERSION" ] && [ -n "$(awk -v old="${OLDVER#v}" '
    function newer(a, b,   x, y, i) { split(a, x, "."); split(b, y, "."); for (i = 1; i <= 3; i++) { if (x[i] + 0 > y[i] + 0) return 1; if (x[i] + 0 < y[i] + 0) return 0 } return 0 }
    /^## / { on = newer($2, old); next } on && /^- /' "$TARGET/.agents/UPDATING.md" 2>/dev/null)" ]; then
  STEPS="steps ${OLDVER#v}"
fi
{
  printf 'version %s\n' "$VERSION"; printf 'harness %s\n' "$(printf '%s' "$HARNESSES" | sed 's/^ *//')"
  [ -n "$GUIDES" ] && printf '%s\n' "$GUIDES"
  [ -n "$GHDISMISS" ] && printf '%s\n' "$GHDISMISS"
  [ -n "$OFFER" ] && printf '%s\n' "$OFFER"
  [ -n "$STEPS" ] && printf '%s\n' "$STEPS"
  # A bot update could not write workflow files: session start has the agent catch up, also after an early merge.
  [ -n "$SKIPPED" ] && printf 'workflows behind\n'
  sort -k2 "$NEWLOCK"
} > "$LOCK"
# Guides the project already meets are kept, so an update never asks about what is already there (ADR 0047).
KEPT="$(cd "$TARGET" && sh .agents/scripts/guides.sh --keep-met | sed 's/^- //' | paste -sd, - | sed 's/,/, /g' || true)"
[ -n "$KEPT" ] && add_to NOTES "Guides kept because the project already meets them: $KEPT"
OPEN_GUIDES="$(cd "$TARGET" && sh .agents/scripts/guides.sh --open | grep -c . || true)"
# Guides nobody decided on yet are offered at session start for a week; the mark is part of this install's commit.
(cd "$TARGET" && sh .agents/scripts/guides.sh --mark-offered) || true

say ""
case "$VERSION" in 0.*) say "Work in progress: agent-playbook $VERSION is a 0.x version. Rules and files may still change between releases." ;; esac
say "agent-playbook $VERSION installed for: $(printf '%s' "$HARNESSES" | sed 's/^ *//')"
[ -n "$ADDED" ] && { say "Added:"; printf '%s' "$ADDED"; }
[ -n "$UPDATED" ] && { say "Updated:"; printf '%s' "$UPDATED"; }
[ -n "$REMOVED" ] && { say "Removed (no longer in the playbook):"; printf '%s' "$REMOVED"; }
[ -n "$NOTES" ] && { say "Notes:"; printf '%s' "$NOTES"; }
[ -n "$SKIPPED" ] && { say "Skipped workflow files (update them with a normal install):"; printf '%s' "$SKIPPED"; }
say "---"
if [ -n "$REPLACED" ]; then
  say "Replaced hand edits in playbook files (see 'git diff'). Move project rules above the playbook block in AGENTS.md or into your own skill:"; printf '%s' "$REPLACED"
fi
# What the user must do, then the next step (ADR 0040). The agent reminds them at each session start.
NEEDS=""
[ -n "$SKIPPED" ] && NEEDS="${NEEDS}  - Nothing by hand: your agent updates the skipped workflow files at its next session start.
"
[ "$OPEN_GUIDES" -gt 0 ] && NEEDS="${NEEDS}  - Choose your guides ($OPEN_GUIDES open; \"the full set\" takes them all): run ./agent guides, or ask your agent.
"
[ "$CODEX_TRUST" -eq 1 ] && NEEDS="${NEEDS}  - In Codex, run /hooks once and trust the playbook hooks (session start, after push). Codex skips new hooks until then.
"
if [ -n "$NEEDS" ]; then say "Needs you:"; printf '%s' "$NEEDS"; else say "Needs you: nothing."; fi
# Steps that no session-start check finds on its own go to STATUS.md, so the agent reminds them until done (ADR 0059).
# Skipped workflow files are not such a step: session start finishes the update PR. The Codex step is one only
# where Codex is in use on this machine, so a bot's update in CI never writes it.
REMIND=""
[ "$CODEX_TRUST" -eq 1 ] && command -v codex >/dev/null 2>&1 && REMIND="${REMIND}- In Codex, run /hooks once and trust the playbook hooks, so session start and after-push run.
"
STATUS="$TARGET/.agents/STATUS.md"
if [ -n "$REMIND" ] && [ -f "$STATUS" ] && grep -q '^## Needs you' "$STATUS"; then
  printf '%s' "$REMIND" | while IFS= read -r item; do
    grep -qxF -- "$item" "$STATUS" && continue
    awk -v item="$item" '
      sec && /^## / { print (first ? "\n" : "") item "\n"; sec = 0 }
      sec && /^[ \t]*$/ { b++; next }
      sec && $0 == "- (nothing)" { next }
      sec { if (first) print ""; else for (; b > 0; b--) print ""; first = 0; b = 0 }
      { print }
      /^## Needs you/ { sec = 1; first = 1; b = 0 }
      END { if (sec) print (first ? "\n" : "") item }' "$STATUS" \
      > "$STATUS.tmp" && mv "$STATUS.tmp" "$STATUS"
  done
fi
say "Next: you review with 'git diff' and commit, then start your agent with ./agent (or ./agent codex, ./agent opencode). It guides you from there."
