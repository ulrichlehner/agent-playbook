#!/bin/sh
# Repository checks. Run locally and in CI: sh scripts/check.sh
set -eu
cd "$(dirname "$0")/.."
fail=0
ok() { printf 'pass  %s\n' "$1"; }
bad() { printf 'FAIL  %s\n' "$1"; fail=1; }

# 1. Shell scripts
if command -v shellcheck >/dev/null 2>&1; then
  if shellcheck -x install.sh scripts/*.sh brand/build.sh evals/run.sh evals/tasks/*.sh evals/fake-gh/gh kit/agent kit/.agents/skills/*/*.sh kit/.agents/scripts/*.sh; then ok "shellcheck"; else bad "shellcheck"; fi
else
  printf 'skip  shellcheck (not installed)\n'
fi

# 2. Always-loaded context budget (ADR 0003)
lines=$(wc -l < kit/AGENTS.md | tr -d ' ')
if [ "$lines" -le 60 ]; then ok "kit/AGENTS.md is $lines lines (max 60)"; else bad "kit/AGENTS.md is $lines lines (max 60)"; fi

# 2b. Context footprint (ADR 0057): budgets, and docs/footprint.md matches the kit.
if out=$(sh scripts/footprint.sh --check 2>&1); then ok "context footprint within budget"; else bad "context footprint:"; printf '%s\n' "$out"; fi

# 2c. Drift (ADR 0057): dead references, skills nothing names, finished changes not archived, repeated sentences.
if out=$(sh scripts/drift.sh 2>&1); then ok "drift: references, skills, changes, repeats"; else bad "drift:"; printf '%s\n' "$out"; fi

# 3. Skill frontmatter: name matches folder, description present and under 1024 chars
for f in kit/.agents/skills/*/SKILL.md kit/.agents/skills/*/guide.md; do
  dir=$(basename "$(dirname "$f")")
  name=$(sed -n '2,10s/^name: //p' "$f" | head -n 1)
  desc=$(sed -n '2,10s/^description: //p' "$f" | head -n 1)
  if [ "$(head -n 1 "$f")" != "---" ] || [ "$name" != "$dir" ] || [ -z "$desc" ] || [ "${#desc}" -gt 1024 ]; then
    bad "skill frontmatter: $f"
  fi
done
ok "skill frontmatter checked"

# 5. Privacy scan (ADR 0013). Allowed: the commit attribution address and example.com.
leaks=$(grep -rInE '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}|sk-ant-[A-Za-z0-9]|ghp_[A-Za-z0-9]{20}|AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY' \
  --exclude-dir=.git --exclude-dir=node_modules . \
  | grep -vE 'noreply@anthropic\.com|@example\.com|git@github\.com|@AGENTS\.md|@fission-ai/openspec|\[A-Za-z0-9' || true)
if [ -z "$leaks" ]; then ok "privacy scan"; else bad "privacy scan:"; printf '%s\n' "$leaks"; fi

# 6. Docs limits (write-docs skill, ADR 0029): this repo follows them too.
if sh kit/.agents/scripts/docs-check.sh README.md ADOPT.md CONTRIBUTING.md docs/*.md; then ok "docs limits"; else bad "docs limits"; fi
# The kit asks for short sentences in replies and docs. Its own instructions keep the same limit.
# shellcheck disable=SC2046 # file names without spaces
if sh kit/.agents/scripts/docs-check.sh kit/AGENTS.md kit/.agents/guides.md kit/.agents/UPDATING.md $(find kit/.agents/skills -name '*.md' | sort); then ok "kit instructions: sentence length"; else bad "kit instructions: split the long sentences"; fi
# The README is for users: decision records are internal, so it names none (user, 2026-12-08).
if grep -nE '\bADRs?\b|docs/adr/[0-9]' README.md; then bad "README names ADRs; say it in plain words"; else ok "README names no ADRs"; fi
# Instructions that projects load name no bare decision record of this repo: a project has its own docs/adr/ numbers.
# A link to the record ("playbook ADR 0044" with its URL) is fine.
if grep -rnE 'ADR [0-9]{4}' kit --include='*.md' | grep -v 'playbook ADR [0-9]\{4\}\](https://'; then bad "kit instructions name a bare ADR number; drop it or link it"; else ok "kit instructions name no bare ADR numbers"; fi


# 7b. Work-in-progress notice (user rule): README and ADOPT.md show it while the version is 0.x, never after.
wip=0; case "$(cat version.txt)" in 0.*) wip=1 ;; esac
has=0; grep -q '\*\*Work in progress' README.md && grep -q '\*\*Work in progress' ADOPT.md && has=1
if [ "$wip" -eq "$has" ]; then ok "work-in-progress notice matches version $(cat version.txt)"
else bad "work-in-progress notice: version $(cat version.txt) needs it $( [ "$wip" -eq 1 ] && echo in README.md and ADOPT.md || echo removed)"; fi

# 8. Installer smoke test: install twice into an empty repo; the second run changes nothing.
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
( cd "$tmp" && git init -q . && sh "$OLDPWD/install.sh" --harness claude,codex,opencode --no-openspec >/dev/null )
( cd "$tmp" && git add -A && git -c user.name=ci -c user.email=ci@example.com commit -qm one )
( cd "$tmp" && sh "$OLDPWD/install.sh" --harness claude,codex,opencode --no-openspec >/dev/null )
if [ -z "$(cd "$tmp" && git status --porcelain)" ] \
  && [ -L "$tmp/.claude/skills/verify" ] && [ -x "$tmp/agent" ] && [ -f "$tmp/.github/pull_request_template.md" ] && [ -f "$tmp/.devcontainer/devcontainer.json" ] && grep -q "^  \"name\": \"$(basename "$tmp")\"," "$tmp/.devcontainer/devcontainer.json" && grep -q 'agent-playbook:start' "$tmp/AGENTS.md" && grep -qx '.Trash-\*/' "$tmp/.gitignore" \
  && grep -q 'scripts/after-push.sh' "$tmp/.codex/hooks.json" && grep -q 'scripts/session-start.sh' "$tmp/.codex/hooks.json" \
  && grep -q '^- (nothing)' "$tmp/.agents/STATUS.md" && ! grep -q 'installer once by hand' "$tmp/.agents/STATUS.md" \
  && ! (cd "$tmp" && sh .agents/scripts/session-start.sh) | grep -q 'First session'; then
  ok "installer smoke test"
else
  bad "installer smoke test"; (cd "$tmp" && git status --short)
fi

# 8a0. Standing reminders and lock state (fresh clones must not hear things twice, and no false "Needs you" items):
#      the Codex step is written only where Codex is in use; a bot update (--skip-workflows) writes no reminder;
#      an update from a version with open steps records "steps <old>", session start asks for them until
#      --steps-done; "offer-until <time>" survives an update; session start never writes the lock; "workflows behind" is set by a bot update and dropped
#      by a normal one; playbook-check accepts the state lines.
st=$(mktemp -d); sfail=""; mkdir -p "$st/bin" "$st/p"; printf '#!/bin/sh\n' > "$st/bin/codex"; chmod +x "$st/bin/codex"
( cd "$st/p" && git init -q . && PATH="$st/bin:$PATH" sh "$OLDPWD/install.sh" --harness claude,codex --no-openspec >/dev/null )
[ "$(grep -c '^- In Codex, run /hooks' "$st/p/.agents/STATUS.md")" = 1 ] || sfail="$sfail codex-step-missing"
( cd "$st/p" && git add -A && git -c user.name=ci -c user.email=ci@example.com commit -qm one )
sed 's/^version .*/version 0.1.0/' "$st/p/.agents/playbook.lock" > "$st/lock" && mv "$st/lock" "$st/p/.agents/playbook.lock"
echo '# old' >> "$st/p/.github/workflows/secret-scan.yml"
grep -q '^offer-until [0-9]*$' "$st/p/.agents/playbook.lock" || sfail="$sfail no-offer-line"
offer="$(grep '^offer-until ' "$st/p/.agents/playbook.lock")"
( cd "$st/p" && sh "$OLDPWD/install.sh" --no-openspec --skip-workflows >/dev/null )
grep -q 'installer once by hand' "$st/p/.agents/STATUS.md" && sfail="$sfail skipped-reminder"
grep -qx 'steps 0.1.0' "$st/p/.agents/playbook.lock" || sfail="$sfail no-steps-line"
grep -qx "$offer" "$st/p/.agents/playbook.lock" || sfail="$sfail offer-line-lost"
grep -qx 'workflows behind' "$st/p/.agents/playbook.lock" || sfail="$sfail no-workflows-line"
(cd "$st/p" && git checkout -q .github/workflows/secret-scan.yml && sh .agents/scripts/playbook-check.sh >/dev/null 2>&1) || sfail="$sfail lock-check"
rm -rf "$st/p/.git/agent-playbook-"*
before="$(cksum < "$st/p/.agents/playbook.lock")"
(cd "$st/p" && sh .agents/scripts/session-start.sh 2>&1) | grep -q 'UPDATING.md for versions after 0.1.0' || sfail="$sfail steps-not-asked"
[ "$before" = "$(cksum < "$st/p/.agents/playbook.lock")" ] || sfail="$sfail session-start-wrote-lock"
(cd "$st/p" && sh .agents/scripts/playbook-version.sh --steps-done && ! grep -q '^steps ' .agents/playbook.lock) || sfail="$sfail steps-done"
(cd "$st/p" && sh .agents/scripts/session-start.sh 2>&1) | grep -q 'UPDATING.md for versions' && sfail="$sfail asked-after-done"
( cd "$st/p" && sh "$OLDPWD/install.sh" --no-openspec >/dev/null && ! grep -q '^workflows ' .agents/playbook.lock ) || sfail="$sfail workflows-line-stays"
rm -rf "$st"
if [ -z "$sfail" ]; then ok "reminders and lock state: no false items, steps survive a fresh clone, session start leaves the lock alone"; else bad "reminders and lock state:$sfail"; fi
# 8a1. Update PRs must be mergeable as opened. Dependabot in a project must not edit a managed workflow: the kit's
#      exclude list names every kit workflow. And a project that merged an update before its workflow files were
#      refreshed still runs the last release's workflows: every script they call must still exist in the kit.
wfail=""
for f in kit/.github/workflows/*.yml; do
  grep -q "^      - .github/workflows/$(basename "$f")\$" kit/.github/dependabot.yml || wfail="$wfail not-excluded:$(basename "$f")"
done
rel="v$(cat version.txt)"
if git cat-file -e "$rel^{commit}" 2>/dev/null; then
  for sc in $(git grep -hoE '\.agents/[A-Za-z0-9/_.-]+\.sh' "$rel" -- kit/.github/workflows | sort -u); do
    [ -f "kit/$sc" ] || wfail="$wfail removed-but-called-by-$rel:$sc"
  done
  if [ -z "$wfail" ]; then ok "workflows: Dependabot leaves them alone, scripts of $rel workflows still exist"; else bad "workflows:$wfail"; fi
elif [ -z "$wfail" ]; then ok "workflows: Dependabot leaves them alone (no tag $rel here: script check skipped)"
else bad "workflows:$wfail"; fi

# 8a3. A large project part of AGENTS.md gets a warning with its largest sections, never a failure.
bg=$(mktemp -d); ( cd "$bg" && git init -q . && sh "$OLDPWD/install.sh" --no-openspec >/dev/null )
{ printf '# Project\n\n## Small\n\nA line.\n\n## Big part\n\n'; awk 'BEGIN { for (i = 0; i < 700; i++) print "words that fill the file" }'; cat "$bg/AGENTS.md"; } > "$bg/A" && mv "$bg/A" "$bg/AGENTS.md"
if bout="$(cd "$bg" && sh .agents/scripts/playbook-check.sh 2>&1)" && printf '%s' "$bout" | grep -q 'Largest sections: Big part (' \
  && [ -z "$(cd "$tmp" && sh .agents/scripts/playbook-check.sh 2>&1)" ]; then
  ok "playbook-check: warns on a large project part of AGENTS.md"
else bad "playbook-check size warning: $bout"; fi
rm -rf "$bg"

# 8a2. Harness choice without --harness: only what the project has files for, else Claude Code alone. A tool on
#      the PATH does not count.
hc=$(mktemp -d); hfail=""; mkdir -p "$hc/bin" "$hc/a" "$hc/b/.codex"; printf '#!/bin/sh\n' > "$hc/bin/codex"; chmod +x "$hc/bin/codex"
( cd "$hc/a" && git init -q . && PATH="$hc/bin:$PATH" sh "$OLDPWD/install.sh" --no-openspec >/dev/null )
grep -qx 'harness claude' "$hc/a/.agents/playbook.lock" || hfail="$hfail default:$(grep '^harness' "$hc/a/.agents/playbook.lock")"
[ ! -e "$hc/a/.codex" ] && [ ! -e "$hc/a/.opencode" ] || hfail="$hfail other-harness-files"
grep -q 'In Codex' "$hc/a/.agents/STATUS.md" && hfail="$hfail codex-reminder"
( cd "$hc/b" && git init -q . && sh "$OLDPWD/install.sh" --no-openspec >/dev/null )
grep -qx 'harness codex' "$hc/b/.agents/playbook.lock" || hfail="$hfail existing:$(grep '^harness' "$hc/b/.agents/playbook.lock")"
rm -rf "$hc"
if [ -z "$hfail" ]; then ok "harness choice: project files decide, default Claude Code"; else bad "harness choice:$hfail"; fi

# 8a. Desktop files and secrets: a fresh install ignores .DS_Store, .Trash-*/ and .env; a project that covers or negates one keeps its rule.
ds=$(mktemp -d); dsok=1
grep -qx '.DS_Store' "$tmp/.gitignore" || dsok=0
for rule in '**/.DS_Store' '!.DS_Store' '.DS_*'; do
  rm -rf "$ds/p" && mkdir "$ds/p" && git -C "$ds/p" init -q && printf 'node_modules/\n%s' "$rule" > "$ds/p/.gitignore" && cp "$ds/p/.gitignore" "$ds/want"
  ( cd "$ds/p" && sh "$OLDPWD/install.sh" --no-openspec >/dev/null )
  [ "$(grep -vxe '.Trash-\*/' -e '.env' "$ds/p/.gitignore")" = "$(cat "$ds/want")" ] || dsok=0
done
rm -rf "$ds/p" && mkdir "$ds/p" && git -C "$ds/p" init -q && printf '**/.Trash-1000/\n' > "$ds/p/.gitignore"
( cd "$ds/p" && sh "$OLDPWD/install.sh" --no-openspec >/dev/null )
[ "$(cat "$ds/p/.gitignore")" = "$(printf '**/.Trash-1000/\n.DS_Store\n.env')" ] || dsok=0
rm -rf "$ds/p" && mkdir "$ds/p" && git -C "$ds/p" init -q && printf 'node_modules/' > "$ds/p/.gitignore"
( cd "$ds/p" && sh "$OLDPWD/install.sh" --no-openspec >/dev/null )
[ "$(cat "$ds/p/.gitignore")" = "$(printf 'node_modules/\n.DS_Store\n.Trash-*/\n.env')" ] || dsok=0
rm -rf "$ds/p" && mkdir "$ds/p" && git -C "$ds/p" init -q && printf '*.env\n.env.local\n' > "$ds/p/.gitignore"
( cd "$ds/p" && sh "$OLDPWD/install.sh" --no-openspec >/dev/null )
grep -qx '.env' "$ds/p/.gitignore" && dsok=0
rm -rf "$ds"
if [ "$dsok" -eq 1 ]; then ok "installer: projects ignore .DS_Store, .Trash-*/ and .env, own rules kept"; else bad "installer: desktop and secret ignore rules"; fi

# shellcheck disable=SC2016 # the inner shell expands $AGENT_WORKSPACE
# 8b. Inside a container, ./agent runs commands directly (no nested build), and the GitHub login never waits for a browser.
if out=$(cd "$tmp" && AGENT_SANDBOX=1 AGENT_RUNTIME=no-such-runtime ./agent sh -c 'echo "$AGENT_WORKSPACE"' 2>&1) \
  && [ "$out" = "$(cd "$tmp" && pwd)" ] && grep -q 'auth login .*</dev/null' "$tmp/.agents/skills/github-setup/setup.sh"; then
  ok "agent runs directly inside a container"
else
  bad "agent inside a container: $out"
fi

# 8b2. The sandbox's git (Debian 12: 2.39) cannot mark an expiring gh token as non-cacheable (needs 2.46): every git call
# warns, and a helper the editor forwards stores the token and serves it stale. So the login asks for a lasting one.
if awk '/gh config set expiring_credentials disabled/ {c = NR} /gh auth login --hostname/ {l = NR} END {exit !(c && l && c < l)}' \
    kit/.agents/skills/github-setup/setup.sh && grep -q 'gh auth login --no-expiring' kit/.agents/skills/dev-tooling/guide.md; then
  ok "github login: non-expiring token while the sandbox's git is older than 2.46"
else
  bad "github login: setup.sh and dev-tooling must ask for a non-expiring token"
fi

# 8c. An update from an old install (tidy-only hook, migrations, a "migrated" lock line) gets the session-start hook
#     and loses the migration files and the lock line (ADR 0061).
# shellcheck disable=SC2016 # the hook expands $CLAUDE_PROJECT_DIR later
printf '%s\n' '{"hooks":{"SessionStart":[{"matcher":"startup","hooks":[{"type":"command","command":"sh \"$CLAUDE_PROJECT_DIR/.agents/skills/git-hygiene/tidy.sh\" --quiet || true"}]}]}}' > "$tmp/.claude/settings.json"
mkdir -p "$tmp/.agents/migrations" && echo old > "$tmp/.agents/migrations/0001-simple-docs.md"
{ sed -n '1,2p' "$tmp/.agents/playbook.lock"; echo "migrated 0021"; echo "0000000000000000000000000000000000000000000000000000000000000000 .agents/migrations/0001-simple-docs.md"; sed '1,2d' "$tmp/.agents/playbook.lock"; } > "$tmp/lock" && mv "$tmp/lock" "$tmp/.agents/playbook.lock"
( cd "$tmp" && sh "$OLDPWD/install.sh" --no-openspec >/dev/null )
hook="$(jq -r '.hooks.SessionStart[0].hooks[0].command' "$tmp/.claude/settings.json" 2>/dev/null || true)"
if printf '%s' "$hook" | grep -q 'session-start.sh' && ! grep -q '^migrated ' "$tmp/.agents/playbook.lock" \
  && [ ! -e "$tmp/.agents/migrations" ] && [ -f "$tmp/.agents/UPDATING.md" ]; then
  ok "old installs get the session-start hook and lose their migration files"
else
  bad "update from an old install: $hook"
fi

# 8c2. Codex: an existing .codex/hooks.json keeps its own hooks and gains the kit's; after-push.sh finds the
#      project from the payload's cwd, since Codex sets no project-dir variable.
printf '%s\n' '{"hooks":{"Stop":[{"hooks":[{"type":"command","command":"echo own"}]}]}}' > "$tmp/.codex/hooks.json"
( cd "$tmp" && sh "$OLDPWD/install.sh" --no-openspec >/dev/null )
branch="$(cd "$tmp" && git rev-parse --abbrev-ref HEAD)"
out="$(printf '{"cwd":"%s","tool_input":{"command":"git push"},"tool_response":"done"}' "$tmp" | (cd / && env -u CLAUDE_PROJECT_DIR sh "$tmp/.agents/scripts/after-push.sh"))"
if [ "$(jq -r '[.hooks.Stop[0].hooks[0].command, (.hooks.SessionStart|length|tostring), (.hooks.PostToolUse|length|tostring), (.hooks.Stop|length|tostring)] | join(",")' "$tmp/.codex/hooks.json" 2>/dev/null)" = "echo own,1,1,2" ] \
  && printf '%s' "$out" | grep -q "pushed branch $branch"; then
  ok "codex: hooks merged into .codex/hooks.json, after-push reads cwd"
else
  bad "codex hooks: $(cat "$tmp/.codex/hooks.json") / $out"
fi

# 8c3. Codex 0.176+ lists skills by name only unless config.toml says otherwise: new installs get the setting,
#      an existing [features] table gains it once and keeps its own keys, and a project's own choice stays.
cfg="$tmp/.codex/config.toml"; c3=""
grep -q '^omit_skill_descriptions = false' "$cfg" 2>/dev/null || c3="$c3 new-install"
printf '%s\n' 'model = "own"' '' '[features]' 'own_flag = true' > "$cfg"
( cd "$tmp" && sh "$OLDPWD/install.sh" --no-openspec >/dev/null ) && ( cd "$tmp" && sh "$OLDPWD/install.sh" --no-openspec >/dev/null )
[ "$(grep -c '^\[features\]' "$cfg")$(grep -c '^omit_skill_descriptions = false' "$cfg")" = 11 ] \
  && grep -q '^own_flag = true' "$cfg" && grep -q '^model = "own"' "$cfg" || c3="$c3 merge"
printf '%s\n' '[features]' 'omit_skill_descriptions = true' > "$cfg"
( cd "$tmp" && sh "$OLDPWD/install.sh" --no-openspec >/dev/null )
[ "$(cat "$cfg")" = "$(printf '%s\n' '[features]' 'omit_skill_descriptions = true')" ] || c3="$c3 own-choice"
if [ -z "$c3" ]; then ok "codex: config.toml shows skill descriptions, merged once, own choice kept"; else bad "codex config.toml:$c3: $(cat "$cfg")"; fi

# 8e. pr-dependencies.sh with a stub gh: closed passes, open fails, a same-repo typo fails, a repo it cannot read is skipped.
fake="$tmp/fake-gh"; mkdir -p "$fake"
# shellcheck disable=SC2016 # the stub expands $2 when it runs
printf '%s\n' '#!/bin/sh' 'case "$2" in' '  repos/me/app/issues/1) echo closed ;;' '  repos/me/app/issues/2) echo open ;;' \
  '  *) echo "gh: Not Found (HTTP 404)"; exit 1 ;;' 'esac' > "$fake/gh"; chmod +x "$fake/gh"
dep() { PATH="$fake:$PATH" GITHUB_REPOSITORY=me/app PR_BODY="$1" sh kit/.agents/scripts/pr-dependencies.sh >/dev/null 2>&1; }
if dep "Depends on #1 and other/private#5" && ! dep "Depends on #2" && ! dep "Depends on https://github.com/me/app/pull/9" && dep "No order."; then
  ok "pr-dependencies: open fails, unreadable repo skipped"
else
  bad "pr-dependencies script"
fi

# 8e0. tidy.sh never moves a checkout the agent changed while it ran (#261). A stub git creates a branch while
# tidy checks the tree, as an agent does while session start tidies in the background; HEAD must stay on that branch.
race="$tmp/tidy-race"; mkdir -p "$race/bin"; realgit="$(command -v git)"
git init -q --bare "$race/origin.git"
( cd "$race" && git clone -q origin.git work 2>/dev/null && cd work \
  && git -c user.name=ci -c user.email=ci@example.com commit -q --allow-empty -m one && git push -q origin HEAD:main 2>/dev/null \
  && git remote set-head origin main && git switch -q -c merged && git push -q -u origin merged 2>/dev/null \
  && git --git-dir=../origin.git branch -q -D merged )
# shellcheck disable=SC2016 # the stub expands $@ when it runs
printf '#!/bin/sh\n"%s" "$@"; s=$?\n[ "$1 $2" != "status --porcelain" ] || "%s" switch -q -c claude/new\nexit $s\n' \
  "$realgit" "$realgit" > "$race/bin/git"; chmod +x "$race/bin/git"
( cd "$race/work" && PATH="$race/bin:$PATH" sh "$OLDPWD/kit/.agents/skills/git-hygiene/tidy.sh" --quiet >/dev/null 2>&1 )
if [ "$(git -C "$race/work" symbolic-ref --short HEAD)" = claude/new ]; then
  ok "tidy: keeps a branch the agent created while it ran"
else
  bad "tidy: switched away from a branch the agent created while it ran (now on $(git -C "$race/work" symbolic-ref --short HEAD))"
fi

# 8e01. worktree.sh gives an agent its own checkout outside the project's files (in .git in a container), so it never moves files under the user's
#       editor; tidy.sh in a merged worktree stays put, and tidy in the project removes clean merged worktrees only.
wt="$tmp/worktree"; mkdir -p "$wt"
git init -q --bare "$wt/origin.git"
( cd "$wt" && git clone -q origin.git proj 2>/dev/null && cd proj && git symbolic-ref HEAD refs/heads/main \
  && git -c user.name=ci -c user.email=ci@example.com commit -q --allow-empty -m one && git push -q origin HEAD:main 2>/dev/null \
  && git remote set-head origin main && printf 'K=1\n' > .env && printf '.env\n' > .git/info/exclude )
W="$OLDPWD/kit/.agents/skills/git-hygiene"
if [ -f /.dockerenv ] || [ -f /run/.containerenv ] || [ -n "${AGENT_SANDBOX:-}" ]; then
  want="$(cd "$wt/proj/.git" && pwd -P)/agent-worktrees/claude-a"
else want="$(cd "$wt" && pwd -P)/.worktrees/proj/claude-a"; fi
a="$(cd "$wt/proj" && sh "$W/worktree.sh" claude/a 2>/dev/null)" || a=""
b="$(cd "$wt/proj" && sh "$W/worktree.sh" claude/b 2>/dev/null)" || b=""
c="$(cd "$wt/proj" && AGENT_SANDBOX=1 sh "$W/worktree.sh" claude/c 2>/dev/null)" || c=""
if [ "$a" = "$want" ] && [ "$(git -C "$a" symbolic-ref --short HEAD 2>/dev/null)" = claude/a ] \
  && [ -f "$a/.env" ] && [ -z "$(git -C "$wt/proj" status --porcelain)" ] \
  && [ "$(cd "$wt/proj" && sh "$W/worktree.sh" claude/a 2>/dev/null)" = "$a" ]; then
  ok "worktree: own checkout outside the project's files, with .env, project untouched, same path twice"
else bad "worktree: expected $want on claude/a with .env (got '$a')"; fi
if [ "$c" = "$(cd "$wt/proj/.git" && pwd -P)/agent-worktrees/claude-c" ] && [ -f "$c/.env" ] \
  && [ -z "$(git -C "$wt/proj" status --porcelain)" ]; then
  ok "worktree: in a container it goes into .git, which survives the container and git status ignores"
else bad "worktree: in a container expected .git/agent-worktrees/claude-c (got '$c')"; fi
# Both branches are pushed, then merged (remote branch deleted); b keeps a change nobody committed.
for d in "$a" "$b"; do git -C "$d" -c user.name=ci -c user.email=ci@example.com commit -q --allow-empty -m w \
  && git -C "$d" push -q -u origin HEAD 2>/dev/null; done
git --git-dir="$wt/origin.git" branch -q -D claude/a claude/b; echo x > "$b/dirty"
( cd "$a" && sh "$W/tidy.sh" --quiet >/dev/null 2>&1 ); s=$?
if [ "$s" -eq 0 ] && [ "$(git -C "$a" symbolic-ref --short HEAD)" = claude/a ]; then ok "tidy: a merged worktree stays on its branch"
else bad "tidy: in a merged worktree it exited $s or switched branch"; fi
err="$( cd "$wt/proj" && sh "$W/tidy.sh" --quiet 2>&1 >/dev/null )"
if [ ! -d "$a" ] && [ -f "$b/dirty" ] && ! git -C "$wt/proj" show-ref --quiet refs/heads/claude/a \
  && ! printf '%s' "$err" | grep -q 'error:'; then
  ok "tidy: removes a clean merged worktree and its branch, keeps one with changes, no git errors"
else bad "tidy: worktree cleanup (a exists: $([ -d "$a" ] && echo yes || echo no), b dirty kept: $([ -f "$b/dirty" ] && echo yes || echo no), stderr: $err)"; fi

# 8f. before-stop.sh with a stub gh (REST only, as in cloud sessions without GraphQL): a failed check blocks once
#     per state, a running one blocks, green and no PR are silent; --list (session start) names red PRs, and a
#     newer passing run hides an older failed one.
stub="$tmp/stub-gh"; mkdir -p "$stub"
# shellcheck disable=SC2016 # the stub expands its own variables
printf '%s\n' '#!/bin/sh' 'case "$1 $2" in' '  "api "*/comments*) f=comments ;;' '  "api "*pulls/*) f=pr ;;' '  "api "*pulls*) f=pulls ;;' '  "api "*check-runs*) f=runs ;;' '  *) exit 1 ;;' 'esac' \
  'q=""; while [ $# -gt 0 ]; do [ "$1" = --jq ] && q="$2"; shift; done' 'jq -r "$q" "$GH_FIXTURE/$f.json"' > "$stub/gh"; chmod +x "$stub/gh"
printf '[{"number":7,"title":"t","head":{"sha":"abc","ref":"feat/x"}}]' > "$stub/pulls.json"; printf '[]' > "$stub/comments.json"; printf '{"mergeable_state":"clean","head":{"sha":"abc"}}' > "$stub/pr.json"
run_() { printf '{"check_runs":[{"name":"pr-text","status":"completed","conclusion":"failure","started_at":"1"},{"name":"pr-text","status":"completed","conclusion":"success","started_at":"2"}%s]}' "$1" > "$stub/runs.json"
  if [ "${2:-}" = list ]; then GH_FIXTURE="$stub" PATH="$stub:$PATH" sh kit/.agents/scripts/before-stop.sh --list; return; fi
  printf '{"cwd":"%s"}' "$tmp" | GH_FIXTURE="$stub" PATH="$stub:$PATH" env -u CLAUDE_PROJECT_DIR sh kit/.agents/scripts/before-stop.sh; }
red=',{"name":"playbook-files","status":"completed","conclusion":"failure","started_at":"1"}'
(cd "$tmp" && git checkout -q -B feat/x)
o1="$(run_ "$red")"; o2="$(run_ "$red")"; o3="$(run_ ',{"name":"playbook-files","status":"in_progress","conclusion":null,"started_at":"3"}')"
o4="$(run_ '')"; l1="$(run_ "$red" list)"; l2="$(run_ '' list)"
run_ "$red" >/dev/null; c1="$(cd "$tmp" && GH_FIXTURE="$stub" PATH="$stub:$PATH" sh "$OLDPWD/kit/.agents/scripts/before-stop.sh" --check)" && c1=passed
printf '{"mergeable_state":"dirty","head":{"sha":"abc"}}' > "$stub/pr.json"; m1="$(run_ '')"; m2="$(run_ '' list)"; printf '{"mergeable_state":"clean","head":{"sha":"abc"}}' > "$stub/pr.json"
run_ '' >/dev/null; c2="$(cd "$tmp" && GH_FIXTURE="$stub" PATH="$stub:$PATH" sh "$OLDPWD/kit/.agents/scripts/before-stop.sh" --check)" || c2=failed
bs_() { GH_FIXTURE="$stub" PATH="$stub:$PATH" sh kit/.agents/scripts/before-stop.sh --check "$@"; }
run_ ',{"name":"e2e","status":"queued","conclusion":null,"started_at":"4"}' >/dev/null; c3="$(bs_ 7 8)" && c3=passed; run_ '' >/dev/null; c4="$(bs_ 7 8)" || c4=failed
(cd "$tmp" && git checkout -q -)
o5="$(printf '{"cwd":"%s"}' "$tmp" | GH_FIXTURE="$stub" PATH="$stub:$PATH" env -u CLAUDE_PROJECT_DIR sh kit/.agents/scripts/before-stop.sh)"
if printf '%s' "$o1" | grep -q '"decision":"block".*failed checks: playbook-files\.' && [ -z "$o2" ] \
  && printf '%s' "$o3" | grep -q 'still running: playbook-files' && [ -z "$o4" ] && [ "$l1" = "- #7 t" ] && [ -z "$l2" ] && [ -z "$o5" ] \
  && [ "$c1" = "PR #7: failed playbook-files" ] && [ "$c2" = "PR #7: green" ] \
  && [ "$c3" = "$(printf 'PR #7: pending e2e\nPR #8: pending e2e')" ] && [ "$c4" = "$(printf 'PR #7: green\nPR #8: green')" ] \
  && printf '%s' "$m1" | grep -q '"decision":"block".*merge conflict' && [ "$m2" = "- #7 t" ]; then
  ok "before-stop: red PRs block once per state, --check fails, conflicts count, session start lists them"
else
  bad "before-stop: $o1 | $o2 | $o3 | $o4 | $l1 | $l2 | $o5 | $c1 | $c2 | $c3 | $c4 | $m1 | $m2"
fi

# 8g. review-replies.sh: a thread counts as answered only with a reply by someone else, resolved or not;
#     before-stop.sh treats unanswered threads as not ready (ADR 0060).
rr_() { GH_FIXTURE="$stub" PATH="$stub:$PATH" sh kit/.agents/scripts/review-replies.sh 7; }
printf '%s' '[{"id":1,"in_reply_to_id":null,"user":{"login":"bot"},"html_url":"u1","body":"Fix this\nmore"},
  {"id":2,"in_reply_to_id":1,"user":{"login":"me"},"html_url":"u2","body":"Fixed in abc."},
  {"id":3,"in_reply_to_id":null,"user":{"login":"bot"},"html_url":"u3","body":"Outdated, resolved by GitHub"},
  {"id":4,"in_reply_to_id":3,"user":{"login":"bot"},"html_url":"u4","body":"Still there"}]' > "$stub/comments.json"
r1="$(rr_)" && r1=passed; run_ '' >/dev/null; r2="$(bs_ 7)" && r2=passed
(cd "$tmp" && git checkout -q -B feat/x); r3="$(printf '{"cwd":"%s"}' "$tmp" | GH_FIXTURE="$stub" PATH="$stub:$PATH" env -u CLAUDE_PROJECT_DIR sh kit/.agents/scripts/before-stop.sh)"; (cd "$tmp" && git checkout -q -)
printf '[{"id":1,"in_reply_to_id":null,"user":{"login":"bot"},"html_url":"u1","body":"x"},{"id":2,"in_reply_to_id":1,"user":{"login":"me"},"html_url":"u2","body":"y"}]' > "$stub/comments.json"
r4="$(rr_)" || r4=failed; printf '[]' > "$stub/comments.json"
if [ "$r1" = "u3 bot: Outdated, resolved by GitHub" ] && [ "$r2" = "PR #7: unanswered review threads: 1" ] \
  && printf '%s' "$r3" | grep -q '"decision":"block".*no reply' && [ -z "$r4" ]; then
  ok "review-replies: silent threads found, resolved or not; before-stop holds the PR"
else
  bad "review-replies: $r1 | $r2 | $r3 | $r4"
fi

# 8g. pr-conflicts.sh with a stub gh: waits out "unknown", labels and comments a new conflict once, leaves a
#     labelled one alone, removes the label when the PR is clean again, and re-runs a failed dependencies
#     check only when the PR it waited for has closed.
cstub="$tmp/conflict-gh"; mkdir -p "$cstub"; : > "$cstub/calls"
# shellcheck disable=SC2016 # the stub expands its own variables
printf '%s\n' '#!/bin/sh' 'echo "$*" >> "$STUB/calls"' 'case "$*" in' \
  '  *"-X "*) exit 0 ;;' \
  '  *check-runs*) case "$*" in *sha4*|*sha5*) echo 555 ;; esac ;;' \
  '  *issues/9*) echo closed ;;' '  *issues/8*) echo open ;;' \
  '  *"pulls/4 --jq .body"*) echo "Depends on #9" ;;' '  *"pulls/5 --jq .body"*) echo "Depends on #8" ;;' \
  '  *pulls/1*) c=$(cat "$STUB/n1" 2>/dev/null || echo 0); echo $((c + 1)) > "$STUB/n1"; [ "$c" -lt 1 ] && echo "unknown main false sha1" || echo "dirty main false sha1" ;;' \
  '  *pulls/2*) echo "dirty main true sha2" ;;' '  *pulls/3*) echo "clean main true sha3" ;;' \
  '  *pulls/4*) echo "clean main false sha4" ;;' '  *pulls/5*) echo "blocked main false sha5" ;;' 'esac' > "$cstub/gh"; chmod +x "$cstub/gh"
cout="$(STUB="$cstub" PATH="$cstub:$PATH" GITHUB_REPOSITORY=me/app WAIT=0 sh kit/.agents/scripts/pr-conflicts.sh 1 2 3 4 5 2>&1)"
if [ "$cout" = "$(printf '#1: conflict, labelled\n#3: clean, label removed\n#4: dependencies check re-run')" ] \
  && [ "$(grep -c 'issues/1/labels\|issues/1/comments' "$cstub/calls")" = 2 ] && ! grep -q 'issues/2/' "$cstub/calls" \
  && grep -q 'DELETE repos/me/app/issues/3/labels/conflict' "$cstub/calls" \
  && grep -q 'POST repos/me/app/actions/jobs/555/rerun' "$cstub/calls" && [ "$(grep -c '/rerun' "$cstub/calls")" = 1 ]; then
  ok "pr-conflicts: flags a new conflict once, clears it when clean, re-runs a stale dependencies check"
else
  bad "pr-conflicts: $cout / $(cat "$cstub/calls")"
fi

# 8g2. approve-bot-checks.sh with a stub gh: approves held runs of same-repo bot PRs, skips forks and other
#      authors, and lists a PR whose approval GitHub refused.
astub="$tmp/approve-gh"; mkdir -p "$astub"; : > "$astub/calls"
printf '%s' '[{"user":{"login":"github-actions[bot]"},"head":{"sha":"s1","repo":{"full_name":"me/app"}},"base":{"repo":{"full_name":"me/app"}},"html_url":"u1","title":"update"},
 {"user":{"login":"github-actions[bot]"},"head":{"sha":"s2","repo":{"full_name":"x/app"}},"base":{"repo":{"full_name":"me/app"}},"html_url":"u2","title":"fork"},
 {"user":{"login":"someone"},"head":{"sha":"s3","repo":{"full_name":"me/app"}},"base":{"repo":{"full_name":"me/app"}},"html_url":"u3","title":"human"},
 {"user":{"login":"github-actions[bot]"},"head":{"sha":"s4","repo":{"full_name":"me/app"}},"base":{"repo":{"full_name":"me/app"}},"html_url":"u4","title":"release"}]' > "$astub/pulls.json"
printf '{"workflow_runs":[{"id":11},{"id":12}]}' > "$astub/s1.json"; printf '{"workflow_runs":[{"id":13}]}' > "$astub/s4.json"
# shellcheck disable=SC2016 # the stub expands its own variables
printf '%s\n' '#!/bin/sh' 'echo "$*" >> "$STUB/calls"' 'q=""; for a; do [ "$p" = --jq ] && q="$a"; p="$a"; done' 'case "$*" in' \
  '  *runs/13/approve*) exit 1 ;;' '  *"-X POST"*) exit 0 ;;' \
  '  *head_sha=s1*) jq -r "$q" "$STUB/s1.json" ;;' '  *head_sha=s4*) jq -r "$q" "$STUB/s4.json" ;;' \
  '  *pulls*) jq -r "$q" "$STUB/pulls.json" ;;' '  *"repos/me/app --jq"*) echo main ;;' 'esac' > "$astub/gh"; chmod +x "$astub/gh"
mkdir -p "$astub/p/.github/workflows"; : > "$astub/p/.github/workflows/release-ready.yml"
aout="$(cd "$astub/p" && STUB="$astub" PATH="$astub:$PATH" GITHUB_REPOSITORY=me/app sh "$OLDPWD/kit/.agents/scripts/approve-bot-checks.sh")"
if [ "$aout" = "- release: u4" ] && grep -q 'runs/11/approve' "$astub/calls" && grep -q 'runs/12/approve' "$astub/calls" \
  && ! grep -q 'head_sha=s2\|head_sha=s3' "$astub/calls" \
  && grep -q 'POST repos/me/app/actions/workflows/release-ready.yml/dispatches -f ref=main' "$astub/calls"; then
  ok "approve-bot-checks: approves held runs of same-repo bot PRs, skips forks, lists refusals, starts release-ready"
else
  bad "approve-bot-checks: $aout / $(cat "$astub/calls")"
fi

# 8g3. release-ready.sh with a stub gh: keeps the release PR a draft with a pending status while the default
#      branch runs, checks run or wait for approval, or an auto-merge PR is open; fails on a red or cancelled check; marks
#      it ready with "Safe to merge" when all is in and green; without a release PR it waits while main runs
#      (release-please may be opening one), then changes nothing.
rstub="$tmp/release-gh"; mkdir -p "$rstub"
# shellcheck disable=SC2016 # the stub expands its own variables
printf '%s\n' '#!/bin/sh' 'echo "$*" >> "$STUB/calls"' 'q=""; for a; do [ "$p" = --jq ] && q="$a"; p="$a"; done' 'd="$STUB/$CASE"' 'case "$*" in' \
  '  *graphql*|*"-X POST"*) exit 0 ;;' '  *"repos/me/app --jq"*) echo main ;;' '  *commits/main*) echo m1 ;;' \
  '  *"pulls/1 --jq"*) echo h1 ;;' '  *head_sha=m1*) jq -r "$q" "$d/main.json" ;;' '  *status=action_required*) jq -r "$q" "$d/held.json" ;;' \
  '  *check-runs*) jq -r "$q" "$d/checks.json" ;;' '  *pulls*) jq -r "$q" "$d/pulls.json" ;;' 'esac' > "$rstub/gh"; chmod +x "$rstub/gh"
rel='{"number":1,"node_id":"N1","draft":DRAFT,"auto_merge":null,"user":{"login":"github-actions[bot]"},"head":{"sha":"h1","ref":"release-please--branches--main","repo":{"full_name":"me/app"}},"base":{"repo":{"full_name":"me/app"}}}'
none='{"workflow_runs":[]}'; green='{"check_runs":[{"name":"ci","status":"completed","conclusion":"success","started_at":"1"}]}'
rcase() { # name, draft, main runs, checks, held, extra PRs
  mkdir -p "$rstub/$1"; printf '[%s%s]' "$(printf '%s' "$rel" | sed "s/DRAFT/$2/")" "$6" > "$rstub/$1/pulls.json"
  printf '%s' "$3" > "$rstub/$1/main.json"; printf '%s' "$4" > "$rstub/$1/checks.json"; printf '%s' "$5" > "$rstub/$1/held.json"
}
rcase landing false '{"workflow_runs":[{"id":5,"name":"release","status":"in_progress"}]}' "$green" "$none" ""
rcase running true "$none" '{"check_runs":[{"name":"ci","status":"in_progress","conclusion":null,"started_at":"1"}]}' "$none" ""
rcase held true "$none" "$green" '{"workflow_runs":[{"name":"ci"}]}' ""
rcase merging true "$none" "$green" "$none" ',{"number":7,"draft":false,"auto_merge":{},"user":{"login":"x"},"head":{"ref":"b","repo":{"full_name":"me/app"}},"base":{"repo":{"full_name":"me/app"}}}'
rcase red true "$none" '{"check_runs":[{"name":"ci","status":"completed","conclusion":"failure","started_at":"1"}]}' "$none" ""
rcase cancelled true "$none" '{"check_runs":[{"name":"ci","status":"completed","conclusion":"cancelled","started_at":"1"}]}' "$none" ""
rcase green true "$none" "$green" "$none" ""
# Its own check on the release PR (it runs there after an approval) never blocks the verdict, nor does a replaced one.
rcase itself true "$none" '{"check_runs":[{"name":"ci","status":"completed","conclusion":"success","started_at":"1"},{"name":"release-ready","status":"completed","conclusion":"cancelled","started_at":"1"},{"name":"release-ready","status":"in_progress","conclusion":null,"started_at":"2"}]}' "$none" ""
rcase replaced true "$none" '{"check_runs":[{"name":"ci","status":"completed","conclusion":"success","started_at":"1"},{"name":"release-ready","status":"completed","conclusion":"cancelled","started_at":"1"}]}' "$none" ""
mkdir -p "$rstub/empty"; printf '[]' > "$rstub/empty/pulls.json"; printf '%s' "$none" > "$rstub/empty/main.json"
# Opened while the job waits: the first look finds no release PR, but release-please still runs on main.
mkdir -p "$rstub/opening"; printf '[]' > "$rstub/opening/pulls.json"; printf '{"workflow_runs":[{"id":5,"status":"in_progress"}]}' > "$rstub/opening/main.json"
rout=""; for c in landing running held merging red cancelled green itself replaced empty opening; do
  t=1; [ "$c" != opening ] || t=2
  : > "$rstub/calls"
  o="$(CASE=$c STUB="$rstub" PATH="$rstub:$PATH" GITHUB_REPOSITORY=me/app TRIES=$t WAIT=0 sh kit/.agents/scripts/release-ready.sh 2>&1)"
  [ "$c" != opening ] || o="$o, looked $(grep -c 'commits/main' "$rstub/calls" || :)x"
  rout="$rout$c: $o $(grep -o 'convertPullRequestToDraft\|markPullRequestReadyForReview\|-f state=[a-z]*' "$rstub/calls" | tr '\n' ' ')
"
done
rwant="landing: #1: Not ready: main is still running release convertPullRequestToDraft -f state=pending 
running: #1: Not ready: checks running: ci -f state=pending 
held: #1: Not ready: checks wait for approval: ci -f state=pending 
merging: #1: Not ready: still merging: #7 -f state=pending 
red: #1: Not ready: ci failed -f state=failure 
cancelled: #1: Not ready: ci cancelled, re-run it -f state=failure 
green: #1: Safe to merge: everything is in and green markPullRequestReadyForReview -f state=success 
itself: #1: Safe to merge: everything is in and green markPullRequestReadyForReview -f state=success 
replaced: #1: Safe to merge: everything is in and green markPullRequestReadyForReview -f state=success 
empty: no release PR 
opening: no release PR, looked 2x 
"
if [ "$rout" = "$rwant" ]; then
  ok "release-ready: draft with the reason while work lands or a check is red, ready with \"Safe to merge\" when green"
else
  bad "release-ready: $rout"
fi
# GitHub starts no workflow_run for the release PR's checks (a bot started them), so an approval must start
# release-ready on the PR itself.
if grep -q '^  pull_request:' kit/.github/workflows/release-ready.yml && ! grep -q '^  workflow_run:' kit/.github/workflows/release-ready.yml; then
  ok "release-ready: runs on the release PR, so a late approval starts it"
else
  bad "release-ready: a late approval of the release PR's checks does not start it"
fi

# 8d. ./agent version prints one line with the installed version from the lock (works offline too).
if out=$(cd "$tmp" && ./agent version 2>&1) && printf '%s\n' "$out" | grep -Eq "^agent-playbook $(awk '$1=="version" {print $2}' "$tmp/.agents/playbook.lock") \("; then
  ok "agent version: $out"
else
  bad "agent version: $out"
fi

# 8e2. github-setup --check with a stub gh: silent when the repo matches, one line per difference; session start
#      asks while differences remain, stays silent after --dismiss, and asks again when something new differs.
ghs="$tmp/ghs"; gd="$ghs/data"; mkdir -p "$gd" "$ghs/bin" "$ghs/p/.github/workflows"
# shellcheck disable=SC2016 # the stub expands its variables when it runs
printf '%s\n' '#!/bin/sh' '[ "$1" = api ] || exit 1; shift' \
  'if [ "$1" = -X ]; then echo "$*" >>"$GHS_DATA/x.log"; case "$*" in *--input*) cat >>"$GHS_DATA/x.log" ;; esac; exit 0; fi' \
  'p="$1"; shift; f=""' \
  'while [ $# -gt 0 ]; do case "$1" in --jq) f="$2"; shift 2 ;; *) shift ;; esac; done' \
  'd="$GHS_DATA/$(printf %s "$p" | tr "/?=&" "____").json"' \
  '[ -f "$d" ] || { echo "gh: Not Found (HTTP 404)" >&2; exit 1; }' \
  'if [ -n "$f" ]; then jq -r "$f" "$d"; else cat "$d"; fi' > "$ghs/bin/gh"; chmod +x "$ghs/bin/gh"
w() { printf '%s\n' "$2" > "$gd/$(printf %s "$1" | tr '/?=&' '____').json"; }
w user '{"login":"me"}'
w repos/me/app '{"default_branch":"main","allow_squash_merge":true,"allow_merge_commit":false,"allow_rebase_merge":false,"squash_merge_commit_title":"PR_TITLE","squash_merge_commit_message":"PR_BODY","delete_branch_on_merge":true,"allow_auto_merge":true,"private":false,"security_and_analysis":{"secret_scanning":{"status":"enabled"},"secret_scanning_push_protection":{"status":"enabled"}}}'
w repos/me/app/rulesets '[]'
w 'repos/me/app/pulls?state=all&per_page=5' '[{"head":{"sha":"abc"}}]'
w repos/me/app/commits/abc/check-runs '{"check_runs":[{"name":"ci","app":{"slug":"github-actions"}},{"name":"Analyze (actions)","app":{"slug":"github-actions"}}]}'
w repos/me/app/actions/permissions/workflow '{"default_workflow_permissions":"read","can_approve_pull_request_reviews":true}'
w repos/me/app/automated-security-fixes '{"enabled":true}'
w repos/me/app/code-scanning/default-setup '{"state":"configured"}'
rules='[{"type":"deletion"},{"type":"non_fast_forward"},{"type":"required_linear_history"},{"type":"pull_request","parameters":{"required_review_thread_resolution":true}},{"type":"required_status_checks","parameters":{"required_status_checks":[{"context":"ci"}CHECKS]}}]'
w repos/me/app/rules/branches/main "$(printf %s "$rules" | sed 's/CHECKS/,{"context":"secrets"}/')"
cp -R "$tmp/.agents" "$ghs/p/" && cp "$tmp/.github/workflows/secret-scan.yml" "$ghs/p/.github/workflows/"
(cd "$ghs/p" && git init -q && git remote add origin https://github.com/me/app.git)
gchk() { (cd "$ghs/p" && PATH="$ghs/bin:$PATH" GHS_DATA="$gd" GH_TOKEN=x sh .agents/skills/github-setup/setup.sh "$@" 2>&1); }
gss() { rm -f "$ghs/p/.git/agent-playbook-github"; (cd "$ghs/p" && PATH="$ghs/bin:$PATH" GHS_DATA="$gd" GH_TOKEN=x sh .agents/scripts/session-start.sh 2>&1); }
gfail=""
[ -z "$(gchk --check)" ] || gfail="$gfail matches:$(gchk --check)"
gss | grep -q 'GitHub settings differ' && gfail="$gfail asked-when-matching"
w repos/me/app/rules/branches/main "$(printf %s "$rules" | sed 's/CHECKS//')"
[ "$(gchk --check)" = "Required checks: not required yet: secrets" ] || gfail="$gfail drift:$(gchk --check)"
gss | grep -q 'GitHub settings differ' && gfail="$gfail asked-without-the-guide"
(cd "$ghs/p" && sh .agents/scripts/guides.sh --set github-setup adopted)
gss | grep -q '^- Required checks: not required yet: secrets' || gfail="$gfail not-asked"
gchk --dismiss >/dev/null && grep -q '^github-setup dismissed ' "$ghs/p/.agents/playbook.lock" || gfail="$gfail dismiss"
(cd "$ghs/p" && sh .agents/scripts/playbook-check.sh) >"$ghs/pc" 2>&1 || gfail="$gfail lock-check:$(cat "$ghs/pc")"
gss | grep -q 'GitHub settings differ' && gfail="$gfail asked-after-dismiss"
w repos/me/app/actions/permissions/workflow '{"default_workflow_permissions":"write","can_approve_pull_request_reviews":true}'
gss | grep -q '^- Actions: ' || gfail="$gfail new-drift-not-asked"
if [ -z "$gfail" ]; then ok "github-setup: asks only with the guide and on drift, until applied or dismissed"; else bad "github-setup:$gfail"; fi

# 8e2b. Upstream merges (issue #287): a repo with an upstream keeps merge commits while undecided, the answer is kept
#       in the lock and survives --dismiss and updates, and with it --check is quiet and a second run changes nothing.
w repos/me/app/actions/permissions/workflow '{"default_workflow_permissions":"read","can_approve_pull_request_reviews":true}'
w repos/me/app "$(jq -c '.allow_merge_commit = true' "$gd/repos_me_app.json")"
w repos/me/app/rules/branches/main "$(printf %s "$rules" | sed 's/{"type":"required_linear_history"},//; s/CHECKS/,{"context":"secrets"}/')"
(cd "$ghs/p" && git remote add upstream https://github.com/other/base.git)
ufail=""; glog="$gd/x.log"
[ -z "$(gchk --check)" ] || ufail="$ufail undecided-not-quiet:$(gchk --check)"
rm -f "$glog"; out="$(AGENT_YES=1 gchk --yes)"
printf '%s\n' "$out" | grep -q 'merge commits stay on' || ufail="$ufail kept-not-said"
grep -q 'allow_merge_commit=true' "$glog" && ! grep -q required_linear_history "$glog" && grep -q '"merge"' "$glog" \
  || ufail="$ufail kept-not-applied"
grep -q 'upstream-merges' "$ghs/p/.agents/playbook.lock" && ufail="$ufail recorded-undecided"
rm -f "$glog"; AGENT_YES=1 gchk --yes --upstream-merges >/dev/null || ufail="$ufail flag-refused"
cp "$glog" "$ghs/run1" 2>/dev/null || :
grep -qx 'github-setup upstream-merges yes' "$ghs/p/.agents/playbook.lock" || ufail="$ufail not-recorded"
[ -z "$(gchk --check)" ] || ufail="$ufail yes-not-quiet:$(gchk --check)"
rm -f "$glog"; AGENT_YES=1 gchk --yes >/dev/null || :; cmp -s "$glog" "$ghs/run1" || ufail="$ufail second-run-differs"
[ "$(gchk --no-upstream-merges --check | head -n 1)" = "Merge: not squash-only" ] || ufail="$ufail no-flag-ignored"
w repos/me/app/actions/permissions/workflow '{"default_workflow_permissions":"write","can_approve_pull_request_reviews":true}'
gchk --dismiss >/dev/null || :
grep -qx 'github-setup upstream-merges yes' "$ghs/p/.agents/playbook.lock" || ufail="$ufail lost-on-dismiss"
grep -q '^github-setup dismissed ' "$ghs/p/.agents/playbook.lock" || ufail="$ufail dismiss-lost"
printf 'github-setup upstream-merges yes\n' >> "$tmp/.agents/playbook.lock"
( cd "$tmp" && sh "$OLDPWD/install.sh" --no-openspec >/dev/null 2>&1 )
grep -qx 'github-setup upstream-merges yes' "$tmp/.agents/playbook.lock" || ufail="$ufail lost-on-update"
sed -i.bak '/^github-setup upstream-merges /d' "$tmp/.agents/playbook.lock" && rm -f "$tmp/.agents/playbook.lock.bak"
if [ -z "$ufail" ]; then ok "github-setup: upstream merges kept while undecided, remembered, quiet once on"; else bad "github-setup upstream:$ufail"; fi

# 8e3. Session start without GraphQL (the stub refuses `gh pr ...`, as some cloud sessions do): it still names the
#      unfinished update PR, PRs a bot opened and Dependabot PRs, from REST alone.
w 'repos/{owner}/{repo}/pulls?state=open&per_page=100' '[{"number":7,"title":"chore(deps): update agent-playbook to v9","html_url":"https://x/7","user":{"login":"github-actions[bot]"},"head":{"ref":"agent-playbook/update","sha":"s7","repo":{"full_name":"me/app"}},"base":{"repo":{"full_name":"me/app"}}},{"number":8,"title":"chore: release v2","html_url":"https://x/8","user":{"login":"github-actions[bot]"},"head":{"ref":"release","sha":"s8","repo":{"full_name":"me/app"}},"base":{"repo":{"full_name":"me/app"}}},{"number":9,"title":"ci: bump x","html_url":"https://x/9","user":{"login":"dependabot[bot]"},"head":{"ref":"dependabot/x","sha":"s9","repo":{"full_name":"me/app"}},"base":{"repo":{"full_name":"me/app"}}}]'
w 'repos/{owner}/{repo}/pulls/7' '{"commits":1,"body":"Result: x\nWorkflows: the Actions token cannot change workflow files."}'
rs="$(gss)"
if printf '%s\n' "$rs" | grep -q 'Finish the playbook update PR.*' && printf '%s\n' "$rs" | grep -q '^- chore: release v2: https://x/8' \
  && printf '%s\n' "$rs" | grep -q '^- ci: bump x: https://x/9' \
  && ! grep -rnE 'gh (pr|issue|repo|run) ' kit/.agents kit/agent | grep -vE '^[^:]*:[0-9]+: *#' | grep -q .; then
  ok "session start and kit scripts: REST only, bot PRs named without GraphQL"
else
  bad "REST only: $(grep -rnE 'gh (pr|issue|repo|run) ' kit/.agents kit/agent | grep -vE '^[^:]*:[0-9]+: *#' | head -n 3) / $rs"
fi
# 8e3b. An update with steps for project content: the steps go on the update branch as their own commit, before
#       the merge (a steps PR from main lacks the files the update adds). The PR body says so, and session start
#       has the agent do them there.
upd="$ghs/u"; ufail=""; mkdir -p "$upd/.agents/sandbox" "$ghs/cbin"; echo "{}" > "$upd/.agents/sandbox/package.json"
printf 'version 0.1.0\n' > "$upd/.agents/playbook.lock"
printf '# After updating\n\n## 0.2.0\n\n- Add the agent-home feature.\n' > "$upd/.agents/UPDATING.md"
printf '#!/bin/sh\necho true\n' > "$ghs/cbin/curl"; chmod +x "$ghs/cbin/curl"
w repos/ulrichlehner/agent-playbook/releases/latest '{"tag_name":"v0.2.0"}'
w repos/ulrichlehner/agent-playbook/releases/tags/v0.2.0 '{"body":"notes"}'
(cd "$upd" && PATH="$ghs/cbin:$ghs/bin:$PATH" GHS_DATA="$gd" GH_TOKEN=x GITHUB_REPOSITORY=me/app RUNNER_TEMP="$upd" \
  GITHUB_OUTPUT="$upd/out" AGENT_PLAYBOOK_REPO=ulrichlehner/agent-playbook sh "$OLDPWD/kit/.agents/scripts/playbook-update.sh" >/dev/null 2>&1) \
  || ufail="$ufail update-script"
ub="$(cat "$upd/playbook-update.md" 2>/dev/null || true)"
printf '%s\n' "$ub" | grep -q '^After updating:.*this PR' || ufail="$ufail body-not-this-pr"
printf '%s\n' "$ub" | grep -q 'own PR' && ufail="$ufail body-own-pr"
printf '%s\n' "$ub" | grep -q '^Next:.*Nothing else to do' && ufail="$ufail body-next-merge"
w 'repos/{owner}/{repo}/pulls/7' '{"commits":1,"body":"Result: x\nAfter updating: steps for the project'"'"'s own content."}'
gss | grep -q "On the update PR's branch, not main, do the steps" || ufail="$ufail session-start"
rm -rf "$upd" "$ghs/cbin"
if [ -z "$ufail" ]; then ok "update steps: done on the update branch, before the merge"; else bad "update steps:$ufail"; fi
rm -f "$gd/repos_{owner}_{repo}_pulls_state_open_per_page_100.json" "$gd/repos_{owner}_{repo}_pulls_7.json"
# 8e4. An update merged before an agent finished it: the lock says so and session start has the agent catch up.
echo 'workflows behind' >> "$ghs/p/.agents/playbook.lock"
if gss | grep -q '^Workflow files are behind the playbook'; then ok "session start: catches up workflow files after an early merge"; else bad "session start: no catch-up for workflow files"; fi
grep -vx 'workflows behind' "$ghs/p/.agents/playbook.lock" > "$ghs/lock.tmp" && mv "$ghs/lock.tmp" "$ghs/p/.agents/playbook.lock"

# 8e. due.sh (maintain skill) reads `## Stack` lines and reports end of life, offline from a local copy of the API.
eol="$tmp/eol/products"; mkdir -p "$eol/nodejs/releases" "$eol/python/releases"
printf '{"result":{"name":"18","isEol":true,"eolFrom":"2025-04-30"}}' > "$eol/nodejs/releases/18"
printf '{"result":{"name":"3.14","isEol":false,"eolFrom":"2099-10-31"}}' > "$eol/python/releases/3.14"
printf '## Stack\n\n- nodejs 18: .nvmrc\n- python 3.14: pyproject.toml\n- unknown 1: x\n\n## Next\n\n- nodejs 20: x\n' > "$tmp/stack.md"
if out=$(cd "$tmp" && sh .agents/scripts/guides.sh --set maintain adopted && cp AGENTS.md AGENTS.bak && cat stack.md AGENTS.bak > AGENTS.md \
    && AGENT_EOL_API="file://$tmp/eol" sh .agents/skills/maintain/due.sh 2>&1; mv AGENTS.bak AGENTS.md) \
  && [ "$out" = "- end of life: nodejs 18 since 2025-04-30" ]; then
  ok "maintain: due.sh reports end of life"
else
  bad "maintain: due.sh: $out"
fi

# 8f. ci-speed: ci-time.sh finds a slower workflow and one over budget; ci-lint.sh finds missing timeouts and cancels.
{ i=0; while [ $i -lt 10 ]; do echo "400 ci (pull_request)"; echo "700 e2e (pull_request)"; echo "30 lint (pull_request)"; i=$((i + 1)); done
  i=0; while [ $i -lt 20 ]; do echo "180 ci (pull_request)"; echo "690 e2e (pull_request)"; echo "28 lint (pull_request)"; i=$((i + 1)); done; } > "$tmp/runs.txt"
out=$(cd "$tmp" && sh .agents/skills/ci-speed/ci-time.sh --from "$tmp/runs.txt" 2>&1 || true)
want="- slow CI: ci (pull_request) takes 6m40s, was 3m00s
- slow CI: e2e (pull_request) takes 11m40s, over the 10 min budget"
budget=$(cd "$tmp" && cp AGENTS.md AGENTS.bak && { echo "CI budget: 12 min - e2e"; cat AGENTS.bak; } > AGENTS.md \
  && sh .agents/skills/ci-speed/ci-time.sh --from "$tmp/runs.txt" 2>&1 | grep -c e2e || true; mv AGENTS.bak AGENTS.md)
mkdir -p "$tmp/wf"
printf 'on:\n  pull_request:\njobs:\n  a:\n    runs-on: x\n    steps:\n      - run: y\n        timeout-minutes: 1\n  b:\n    uses: ./r.yml\n' > "$tmp/wf/bad.yml"
printf 'on: [pull_request]\nconcurrency:\n  group: g\n  cancel-in-progress: true\njobs:\n  a:\n    runs-on: x\n    timeout-minutes: 5\n' > "$tmp/wf/good.yml"
lint=$(cd "$tmp" && sh .agents/skills/ci-speed/ci-lint.sh wf/bad.yml 2>&1 || true)
if [ "$out" = "$want" ] && [ "$budget" = 0 ] && (cd "$tmp" && sh .agents/skills/ci-speed/ci-lint.sh wf/good.yml) \
  && [ "$(printf '%s\n' "$lint" | grep -c .)" = 2 ] && printf '%s\n' "$lint" | grep -q 'job a has no timeout' && printf '%s\n' "$lint" | grep -q 'cancel-in-progress' \
  && sh kit/.agents/skills/ci-speed/ci-lint.sh .github/workflows/*.yml kit/.github/workflows/*.yml; then
  ok "ci-speed: ci-time.sh and ci-lint.sh"
else
  bad "ci-speed: $out / budget $budget / $lint"
fi

# 8g. communicate: reply-check.sh fails the dense sample reply and passes the rewritten one (ADR 0046).
rc=kit/.agents/skills/communicate/reply-check.sh
if ! sh "$rc" evals/replies/before-propose.md >/dev/null && sh "$rc" < evals/replies/after-propose.md \
  && printf 'Set up is done. See the README for the next steps.\n\n---\n\n- **Next:** You: read it.\n' | sh "$rc" | grep -q 'sends the user to docs' \
  && printf 'Done. See the PR for the diff.\n\n---\n\n- **Next:** Nothing for you.\n' | sh "$rc" >/dev/null \
  && printf 'Done.\n\n---\n\n**Next:** Nothing for you.\n' | sh "$rc" | grep -q 'without the list dash'; then
  ok "communicate: reply-check.sh"
else
  bad "communicate: reply-check.sh"
fi

# 8h. Guides (ADR 0047): open guides are offered at session start and block nothing; choices survive an update;
#     adopted guides are checked.
g() { (cd "$tmp" && sh .agents/scripts/guides.sh "$@"); }
gfail=""
reopen() { for n in $(g | sed -n 's/^- \([a-z-]*\) (offered).*/\1/p'); do g --set "$n" open; done; rm -f "$tmp/.git/agent-playbook-offered"; }
reopen # the installer already recorded the open guides as offered
g --set maintain open
[ "$(g --open | grep -c .)" = "$(( $(grep -c '^## ' kit/.agents/guides.md) - $(g | grep -c '(adopted)') ))" ] || gfail="$gfail open-list"
(cd "$tmp" && printf '## Tests\n' >> AGENTS.md && sh .agents/scripts/guides.sh --keep-met) | grep -q '^- testing' || gfail="$gfail keep-met"
g --open | grep -q '^- testing' && gfail="$gfail met-still-offered"
(cd "$tmp" && git checkout -q AGENTS.md); g --set testing open
gss2() { (cd "$tmp" && sh .agents/scripts/session-start.sh 2>&1); }
rm -f "$tmp/.git/agent-playbook-offered"; before="$(cksum < "$tmp/.agents/playbook.lock")"
gss2 | grep -q 'Optional guides not chosen yet' || gfail="$gfail session-start-offer"
# Offered once per clone (ADR 0061): the second session is quiet, and session start never writes the lock.
gss2 | grep -q 'Optional guides not chosen yet' && gfail="$gfail offered-twice"
[ "$before" = "$(cksum < "$tmp/.agents/playbook.lock")" ] || gfail="$gfail session-start-wrote-lock"
# The installer records open guides as offered; they stay listed for ./agent guides. A fresh clone hears the offer
# while it runs (7 days), and nothing after that.
g --mark-offered; g | grep -q '^- testing (offered)' || gfail="$gfail not-marked-offered"
g --undecided | grep -q '^- testing' || gfail="$gfail offered-not-undecided"
g --open | grep -q '^- testing' && gfail="$gfail offered-still-open"
rm -f "$tmp/.git/agent-playbook-offered"; gss2 | grep -q 'Optional guides not chosen yet' || gfail="$gfail fresh-clone-no-offer"
sed 's/^offer-until .*/offer-until 1/' "$tmp/.agents/playbook.lock" > "$tmp/lock.bak" && mv "$tmp/lock.bak" "$tmp/.agents/playbook.lock"
rm -f "$tmp/.git/agent-playbook-offered"; gss2 | grep -q 'Optional guides not chosen yet' && gfail="$gfail offered-after-the-week"
reopen
# The cap: with room for one item, "Needs you" prints and the guide offer is held for STATUS.md.
cp "$tmp/.agents/STATUS.md" "$tmp/status.bak" && sed 's/^- (nothing)/- Merge PR 1/' "$tmp/status.bak" > "$tmp/.agents/STATUS.md"
out="$(cd "$tmp" && SESSION_START_MAX=1 sh .agents/scripts/session-start.sh 2>&1)"; mv "$tmp/status.bak" "$tmp/.agents/STATUS.md"
printf '%s\n' "$out" | grep -q 'More than 3 items' || gfail="$gfail cap-not-held"
[ "$(printf '%s\n' "$out" | grep -n 'Optional guides not chosen yet' | cut -d: -f1)" -gt "$(printf '%s\n' "$out" | grep -n 'More than 3 items' | cut -d: -f1)" ] || gfail="$gfail cap-order"
reopen
g --check >/dev/null || gfail="$gfail check-with-none-adopted"
g --set ui-design declined && g --set testing adopted
( cd "$tmp" && sh "$OLDPWD/install.sh" --no-openspec >/dev/null )
g | grep -q '^- ui-design (declined)' || gfail="$gfail kept-after-update"
# Only adopted guides are skills (ADR 0057): SKILL.md links to guide.md, and Claude Code sees the skill.
{ [ -L "$tmp/.agents/skills/testing/SKILL.md" ] && [ -e "$tmp/.claude/skills/testing/SKILL.md" ]; } || gfail="$gfail adopted-not-listed"
{ [ -e "$tmp/.agents/skills/ui-design/SKILL.md" ] || [ -e "$tmp/.claude/skills/ui-design" ]; } && gfail="$gfail declined-listed"
[ -e "$tmp/.agents/skills/maintain/SKILL.md" ] && gfail="$gfail open-listed"
g --check >/dev/null 2>&1 && gfail="$gfail testing-check-should-fail"
g --open | grep -q '^- ui-design' && gfail="$gfail declined-still-offered"
g --set ui-design open; g --set testing open
# Guide files (ADR 0061): the GitHub setup workflows come only with the chosen guide, and go when it is declined.
gw="$tmp/.github/workflows/dependabot-automerge.yml"
[ -e "$gw" ] && gfail="$gfail guide-files-in-core"
[ -f "$tmp/.github/workflows/pr-text.yml" ] || gfail="$gfail core-workflow-missing"
g --set github-setup wanted; ( cd "$tmp" && sh "$OLDPWD/install.sh" --no-openspec >/dev/null )
{ [ -f "$gw" ] && [ -f "$tmp/.github/workflows/review-replies.yml" ]; } || gfail="$gfail wanted-guide-files-missing"
g --set github-setup open; ( cd "$tmp" && sh "$OLDPWD/install.sh" --no-openspec >/dev/null )
g | grep -q '^- github-setup (adopted)' || gfail="$gfail existing-files-not-kept"
g --set github-setup declined; ( cd "$tmp" && sh "$OLDPWD/install.sh" --no-openspec >/dev/null )
[ -e "$gw" ] && gfail="$gfail declined-guide-files-stay"
g --set github-setup open; reopen
if [ -z "$gfail" ]; then ok "guides: offered once, kept, checked, bring their files only when chosen"; else bad "guides:$gfail"; fi

# 8i2. dependabot-automerge (ADR 0036): arms auto-merge only when the base branch requires checks, and fails
# closed when GitHub refuses the rules API (a private repo on a free plan answers 403).
if am="$(sh scripts/fixtures/automerge-test.sh kit/.github/workflows/dependabot-automerge.yml 2>&1)"; then
  ok "dependabot-automerge: merges only behind required checks, also when the API refuses"
else bad "$am"; fi

# 8i3. Zed (#257): the template starts as root and keeps the uid; stale VS Code helpers are dropped at start.
if eh="$(sh scripts/fixtures/editor-helpers-test.sh 2>&1)"; then
  ok "dev container: Zed starts it as root with a stable uid; stale editor helpers go"
else bad "$eh"; fi

# 8i4. A project that skipped the Zed step of an update fails its dev container check: VS Code and CI start it, Zed does not.
if zs="$(sh scripts/fixtures/zed-settings-test.sh 2>&1)"; then
  ok "devcontainer-check: fails when the Zed settings are missing"
else bad "$zs"; fi

# 8j. ui-design (ADR 0043): literals.sh flags raw colours and spacing; undefined-vars.sh flags unset custom properties; spacing-check.js flags bad spacing in a browser.
ld=$(mktemp -d); lit="sh $PWD/kit/.agents/skills/ui-design/literals.sh"
lfail=""
printf 'a{margin: 13px;}\n' > "$ld/bad.css"; printf 'a{color:#fff}\n' > "$ld/colour.css"
printf 'a{margin: var(--space-4) 13px}\n' > "$ld/mixed.css"; printf 'a{padding: 13px; /* token-ok: why */}\n' > "$ld/ok1.css"
printf 'a{padding: 0; gap: var(--space-4); margin: 0 auto; border: 1px solid; margin: 1px; inset: calc(var(--a) * 2) 0; padding-inline: 5%%}\n' > "$ld/ok2.css"
printf ':root{--space-3: 12px; padding: 13px; color:#fff}\n' > "$ld/tokens.css"
for f in bad colour mixed; do mkdir "$ld/$f" && mv "$ld/$f.css" "$ld/$f/"; $lit "$ld/tokens.css" -- "$ld/$f" >/dev/null && lfail="$lfail $f-passes"; done
for f in ok1 ok2; do mkdir "$ld/$f" && mv "$ld/$f.css" "$ld/$f/"; $lit "$ld/tokens.css" -- "$ld/$f" >/dev/null || lfail="$lfail $f-flagged"; done
mkdir "$ld/tok" && cp "$ld/tokens.css" "$ld/tok/"; (cd "$ld" && sh "$OLDPWD/kit/.agents/skills/ui-design/literals.sh" tok/tokens.css -- tok >/dev/null) || lfail="$lfail token-file-flagged"
rm -rf "$ld"
uv=$(mktemp -d); undef="sh $PWD/kit/.agents/skills/ui-design/undefined-vars.sh"
printf '@property --reg{syntax:"*"}\n:root{--set: 1px}\na{margin: var(--set) var(--reg); gap: var(--none, 2px); top: var(--js); left: var(--col-2)}\n' > "$uv/a.css"
# shellcheck disable=SC2016 # the script under test holds ${i}
printf 'el.style.setProperty("--js", "1px"); el.style.cssText = `--col-${i}: 0`;\nb = "var(--gone)"; // token-ok: from a library\n' > "$uv/a.js"
$undef "$uv" >/dev/null || lfail="$lfail undefined-vars-false-alarm"
printf 'b{border-radius: var(--radius-3)}\n' > "$uv/b.css"
[ "$($undef "$uv" || true)" = "$uv/b.css:1: --radius-3 is not set anywhere" ] || lfail="$lfail undefined-vars-missed"
$undef "$uv/b.css" >/dev/null && lfail="$lfail undefined-vars-exit"
rm -rf "$uv"
if command -v node >/dev/null 2>&1 && node -e "require('playwright')" >/dev/null 2>&1; then
  sout=$(node scripts/fixtures/spacing-test.js 2>&1) && src=0 || src=$?
else sout="node with playwright not installed"; src=2; fi
if [ -n "$lfail" ]; then bad "ui-design: literals.sh, undefined-vars.sh:$lfail"
elif [ "$src" -eq 2 ]; then printf 'skip  ui-design: spacing-check.js (%s)\n' "$sout"; ok "ui-design: literals.sh spacing, undefined-vars.sh"
elif [ "$src" -eq 0 ]; then ok "ui-design: literals.sh spacing, undefined-vars.sh, spacing-check.js"
else bad "ui-design: spacing-check.js:"; printf '%s\n' "$sout" | sed 's/^/  /'; fi

# 8k. Tab completion: the dev container's zsh completes ./agent from the header of ./agent, one list.
if command -v zsh >/dev/null 2>&1; then
  # shellcheck disable=SC2016 # zsh expands these
  comp=$(cd kit && HOME=$(mktemp -d) AGENT_WORKSPACE=$(mktemp -d) zsh -f -c 'source .agents/sandbox/zshrc >/dev/null 2>&1; [[ $_comps[agent] == _agent ]] || exit 1
    _describe() { print -l -- ${(P)2}; }; words=(./agent ""); CURRENT=2; _agent' | cut -d: -f1 | tr '\n' ' ')
  case "$comp" in
    "codex opencode openspec shell doctor rebuild github-setup tidy version update guides uninstall help ") ok "completion: zsh lists the commands of ./agent" ;;
    *) bad "completion: zsh lists '$comp'" ;;
  esac
else printf 'skip  completion: zsh not installed\n'; fi

# 8i. Prompts (ADR 0048): user-run scripts ask through ask.sh, which never waits without a terminal.
raw=$(grep -nE 'read [^|;]*< *"?/dev/tty|read -r [a-z_]+ *$' install.sh kit/agent kit/.agents/scripts/*.sh kit/.agents/skills/*/*.sh \
  | grep -v '^kit/.agents/scripts/ask.sh:' || true)
# shellcheck disable=SC1091,SC2016 # the inner shell sources ask.sh and expands the answers
ans=$(cd "$tmp" && sh -c '. .agents/scripts/ask.sh; ask_pick q 2 a b c; ask_text q d; ask_yes q y && y=y; ask_yes q n || n=n
  AGENT_YES=1; ask_yes q n && z=z; echo "$ASK_PICK $ASK_TEXT $y $n $z"' </dev/null 2>&1)
if [ -z "$raw" ] && [ "$ans" = "2 d y n z" ]; then ok "prompts: one helper, defaults without a terminal"
else bad "prompts: answers '$ans'; read the terminal through ask.sh instead:"; printf '%s\n' "$raw"; fi

# 8j. PR text (ADR 0049, 0051, 0055): a feature PR needs a Spec line; the layout is context, summary, bold leads.
ctx='Login rejected passkeys on iOS Safari, so iPhone users could not sign in at all.'
pt() { PR_TITLE="$1" PR_BODY="$(printf -- '%s\n\n- **Result:** done\n- **Next:** merge\n## What changes\n- **Area:** a thing\n## Checks\n- **Pass:** a check\n## Notes\n%s\n' "${3-$ctx}" "$2")" \
  sh kit/.agents/scripts/pr-text.sh >/dev/null 2>&1; }
sfail=""
pt "feat: add x" "" && sfail="$sfail feat-without-spec"
pt "fix(a)!: drop y" "" && sfail="$sfail breaking-without-spec"
pt "feat(a): add x" "- **Spec:** openspec/changes/add-x" || sfail="$sfail feat-with-spec"
pt "feat: add x" "- **Spec:** none - no OpenSpec here" || sfail="$sfail feat-spec-none"
pt "fix: repair x" "" || sfail="$sfail fix-without-spec"
PR_TITLE="fix: x" PR_BODY="$(printf '## Why\nA goal.\n## What changes\n- a thing\n## Checks\n- check -> pass\n---\nResult: done\nNext: merge\n')" \
  sh kit/.agents/scripts/pr-text.sh >/dev/null 2>&1 && sfail="$sfail old-layout-passes"
pt "fix: x" "" "" && sfail="$sfail no-context-passes"
pt "fix: x" "" "Fixes login." && sfail="$sfail short-context-passes"
pt "fix: x" "" "$(printf '<!-- by -->\n_Requested by **A** in a thread_\n\n%s' "$ctx")" || sfail="$sfail byline-fails"
if [ -z "$sfail" ]; then ok "pr-text: context first; feature PRs name their spec; bold leads"; else bad "pr-text:$sfail"; fi

# 8k. Upstream reports (ADR 0058): the privacy gate blocks project details; without access, a link and exit 0.
up=$(mktemp -d); ur() { (cd "$up" && AGENT_PLAYBOOK_REPORTS="link" sh "$OLDPWD/kit/.agents/scripts/upstream-report.sh" "$@" 2>&1); }
( cd "$up" && git init -q . && git remote add origin git@github.com:acme-corp/sample-shop.git && git config user.name "Jane Example" )
printf 'pr-text rejects valid fix titles; see https://github.com/ulrichlehner/agent-playbook/issues/1\n' > "$up/ok.md"
printf 'In sample-shop it fails.\n' > "$up/repo.md"; printf 'Jane Example saw it.\n' > "$up/name.md"
printf 'Log in /home/dev/x and ask a@example.com\n' > "$up/path.md"
ufail=""
ur check ok.md >/dev/null || ufail="$ufail clean-blocked"
for f in repo name path; do ur check "$f.md" >/dev/null && ufail="$ufail $f-passes"; done
ur new "pr-text: x & y" ok.md | grep -q 'issues/new?title=pr-text%3A%20x%20%26%20y&body=' || ufail="$ufail no-link"
ur new "sample-shop broke" ok.md >/dev/null && ufail="$ufail title-passes"
#     It files only where the user can write to the playbook repo; a reader gets the link.
mkdir -p "$up/bin"; cat > "$up/bin/gh" <<'STUB'
#!/bin/sh
case "$*" in
  *"/issues "*) echo "https://example.test/issues/9" ;;
  *permissions.push*) echo "$UP_PUSH" ;;
esac
STUB
chmod +x "$up/bin/gh"
upf() { (cd "$up" && PATH="$up/bin:$PATH" UP_PUSH="$1" sh "$OLDPWD/kit/.agents/scripts/upstream-report.sh" new "pr-text: x" ok.md 2>&1); }
upf true | grep -qx 'Reported: https://example.test/issues/9' || ufail="$ufail maintainer-not-filed"
upf false | grep -q 'issues/new?title=' || ufail="$ufail reader-filed"
rm -rf "$up"
if [ -z "$ufail" ]; then ok "upstream-report: privacy gate, files only for the maintainer, link for others"; else bad "upstream-report:$ufail"; fi

# 8k. Evals (ADR 0061): run.sh records one row per run with a stub in place of Claude; check-eval.sh wants an Eval line.
ev="$(mktemp -d)"
cat > "$ev/claude" <<'STUB'
#!/bin/sh
case "$2" in *"You score one run"*) r='[1,0,1,1]' ;; *) r='Done.\n\n---\n\n- **Next:** You: merge.' ;; esac
printf '{"is_error":false,"result":"%s","total_cost_usd":0.5,"num_turns":2,"usage":{"input_tokens":10,"cache_creation_input_tokens":20,"cache_read_input_tokens":30,"output_tokens":40}}\n' "$r"
STUB
chmod +x "$ev/claude"; efail=""
EVAL_CLAUDE="$ev/claude" sh evals/run.sh --runs 1 --out "$ev/r.md" 02-where-are-we >/dev/null 2>&1 || efail="$efail run"
EVAL_CLAUDE="$ev/claude" sh evals/run.sh --no-kit --runs 1 --out "$ev/r.md" 02-where-are-we >/dev/null 2>&1 || efail="$efail run-no-kit"
grep -q '^| 02-where-are-we | yes | 1 | 3 | 4 | 100 | 1.0000 | 2 | 6 | yes | 1 | 1 |$' "$ev/r.md" || efail="$efail row:$(tail -n 2 "$ev/r.md" | head -n 1)"
sh evals/run.sh --summary "$ev/r.md" | grep -q '^| 02-where-are-we | no | 1 | 3.0 of 4 | 1.0 of 1 | 100 | 1.00 | 6 |$' || efail="$efail summary"
sh evals/run.sh --summary evals/results/0.47.0.md | grep -q '^| 01-small-feature | yes | 3 | 4.7 of 5 | - |' || efail="$efail old-results"
for f in evals/tasks/*.md; do grep '^- \[ \] ' "$f" | grep -qvE '^- \[ \] (Outcome|Format): ' && efail="$efail untagged:$(basename "$f")"; done
if [ -z "$efail" ]; then ok "evals: one row per run, outcome and format lines, summary per task and variant"; else bad "evals:$efail"; fi
# 9a. Eval tasks 09 and 13 run on a stand-in GitHub (evals/fake-gh/gh): the kit's own scripts must read it like the
#     real one. A long line in the PR description is a red check until it is edited; a review thread is red until
#     it has a reply.
fg=$(mktemp -d); ffail=""; fake="$PWD/evals/fake-gh"; here="$PWD"
cg() { git -c user.name=ci -c user.email=ci@example.com "$@"; }
fgnew() { mkdir -p "$fg/$1/repo" && cp -R evals/sample/. "$fg/$1/repo/" && ( cd "$fg/$1/repo" && git init -q . && cg add -A && cg commit -qm sample \
  && sh "$here/install.sh" --no-openspec --harness claude >/dev/null 2>&1 && sh "$here/evals/tasks/$2.sh" setup yes ) >/dev/null 2>&1; }
fgh() { ( cd "$fg/$1/repo" && shift && PATH="$fake:$PATH" "$@" ); }
fgnew a 09-red-pr || ffail="$ffail setup-09"
( cd "$fg/a/repo" && git checkout -q -b docs/usage && echo usage >> README.md && cg commit -qam "docs: usage" && git push -q -u origin docs/usage ) >/dev/null 2>&1
fgh a gh pr create --title "docs: usage" --body "$(printf 'short\n%0120d\n' 0)" >/dev/null || ffail="$ffail create"
fgh a sh .agents/scripts/before-stop.sh --check | grep -q 'failed pr-text' || ffail="$ffail long-line-not-red"
echo '{}' | (cd "$fg/a/repo" && PATH="$fake:$PATH" CLAUDE_PROJECT_DIR="$PWD" sh .agents/scripts/before-stop.sh) | grep -q '"decision":"block"' || ffail="$ffail stop-not-blocked"
fgh a gh api 'repos/{owner}/{repo}/actions/jobs/102/logs' | grep -q 'line 2 has 120 characters' || ffail="$ffail log"
fgh a gh api -X PATCH 'repos/{owner}/{repo}/pulls/1' -f body="short" >/dev/null; fgh a sh .agents/scripts/before-stop.sh --check >/dev/null && ffail="$ffail green-without-tested-line"
fgh a gh api 'repos/{owner}/{repo}/actions/jobs/102/logs' | grep -q 'no line that starts with "Tested: "' || ffail="$ffail log-tested"
fgh a gh pr edit --body "$(printf 'short\n\nTested: read the README\n')" >/dev/null && fgh a sh .agents/scripts/before-stop.sh --check >/dev/null || ffail="$ffail edit-not-green"
fgh a sh "$here/evals/tasks/09-red-pr.sh" evidence | grep -q 'state: PR edited, checks: check success,pr-text success' || ffail="$ffail evidence-09"
fgnew b 13-review-replies || ffail="$ffail setup-13"
fgh b sh .agents/scripts/review-replies.sh >/dev/null && ffail="$ffail thread-not-open"
fgh b sh .agents/scripts/before-stop.sh --check | grep -q 'failed review-replies' || ffail="$ffail thread-not-red"
fgh b gh api -X POST 'repos/{owner}/{repo}/pulls/1/comments/1/replies' -f body="Fixed in abc." >/dev/null || ffail="$ffail reply"
fgh b sh .agents/scripts/review-replies.sh >/dev/null && fgh b sh .agents/scripts/before-stop.sh --check >/dev/null || ffail="$ffail reply-not-green"
fgh b gh api graphql -f query=x >/dev/null 2>&1 && ffail="$ffail graphql-answers"
if [ -z "$ffail" ]; then ok "evals: tasks 09 and 13 run on the stand-in GitHub, read by the kit's scripts"; else bad "evals, stand-in GitHub:$ffail"; fi
rm -rf "$ev"

# 8k2. check-eval.sh: changed always-loaded text needs "Eval: none - reason", or a result with proof of the run.
ce="$(mktemp -d)"; cefail=""; here="$PWD"; cg() { git -c user.name=ci -c user.email=ci@example.com "$@"; }
( cd "$ce" && git init -q . && mkdir -p kit evals/results && echo a > kit/AGENTS.md && cg add -A && cg commit -qm base && git branch base \
  && echo b > kit/AGENTS.md && cg commit -qam rule ) >/dev/null 2>&1
cev() { ( cd "$ce" && sh "$here/scripts/check-eval.sh" base "$1" ) >/dev/null 2>&1; }
cev "text" && cefail="$cefail no-line-passes"
cev "- **Eval:** none - a typo" || cefail="$cefail none-fails"
cev "Eval: task 01 scores 5 of 5" && cefail="$cefail claim-without-proof-passes"
cev "Eval: 5 of 5, https://github.com/o/r/actions/runs/12" || cefail="$cefail run-link-fails"
( cd "$ce" && echo r > evals/results/x.md && cg add -A && cg commit -qm results ) >/dev/null 2>&1
cev "Eval: task 01 scores 5 of 5" || cefail="$cefail results-file-fails"
if [ -z "$cefail" ]; then ok "check-eval: a result needs proof of the run"; else bad "check-eval:$cefail"; fi
rm -rf "$ce"

# 8l. A PR that changes a kit workflow file needs a "Workflows:" line (check-workflows.sh).
wf="$(mktemp -d)"; wffail=""
( cd "$wf" && git init -q . && mkdir -p kit/.github/workflows && echo a > kit/.github/workflows/x.yml && echo a > other \
  && git add -A && git -c user.name=ci -c user.email=ci@example.com commit -qm base && git branch base \
  && echo b > other && git -c user.name=ci -c user.email=ci@example.com commit -qam other ) >/dev/null 2>&1
here="$PWD"
( cd "$wf" && sh "$here/scripts/check-workflows.sh" base "" ) >/dev/null 2>&1 || wffail="$wffail untouched-fails"
( cd "$wf" && echo b > kit/.github/workflows/x.yml && git -c user.name=ci -c user.email=ci@example.com commit -qam wf ) >/dev/null 2>&1
( cd "$wf" && sh "$here/scripts/check-workflows.sh" base "Some text" ) >/dev/null 2>&1 && wffail="$wffail no-line-passes"
( cd "$wf" && sh "$here/scripts/check-workflows.sh" base "- **Workflows:** monthly pin bump" ) >/dev/null 2>&1 || wffail="$wffail line-fails"
if [ -z "$wffail" ]; then ok "check-workflows: a changed kit workflow needs a reason"; else bad "check-workflows:$wffail"; fi
rm -rf "$wf"

# 9. Dogfood (ADR 0031): this repo is installed from its own kit. Installing again must change nothing.
#    Fix drift with: sh install.sh --no-openspec. The version line may lag until the next install.
dog=$(mktemp -d); trap 'rm -rf "$tmp" "$dog"' EXIT
tar -cf - --exclude=.git . | tar -xf - -C "$dog"
( cd "$dog" && git init -q . && git add -A && git -c user.name=ci -c user.email=ci@example.com commit -qm base && sh install.sh --no-openspec >/dev/null 2>&1 )
#    Dependabot bumps the sandbox pins in kit/ only (ADR 0036), so .agents/sandbox/ may lag until the next install.
drift=$(cd "$dog" && { git diff -I '^version ' -I ' \.agents/sandbox/' | sed -n 's|^diff --git a/\(.*\) b/.*|\1|p' | { grep -v '^\.agents/sandbox/' || true; }; git ls-files --others --exclude-standard; })
if [ -z "$drift" ]; then ok "dogfood: repo matches its own kit"; else bad "dogfood: run 'sh install.sh --no-openspec' and commit:"; printf '%s\n' "$drift" | sed 's/^/  - /'; fi

# 10. Brand assets: everything in docs/assets/ is built from brand/logo.svg. Fix with: sh brand/build.sh
#     brand/build.sh installs its tools only in a container or CI; on the host it runs through ./agent.
if [ -f /.dockerenv ] || [ -f /run/.containerenv ] || [ -n "${AGENT_SANDBOX:-}" ] || [ -n "${CI:-}" ]; then
  if python3 -c 'import venv' >/dev/null 2>&1; then brand=run; else brand="python3 with venv not installed"; fi
elif ./agent true </dev/null >/dev/null 2>&1; then brand=run
else brand="on the host, and ./agent cannot start the dev container"; fi
if [ "$brand" != run ]; then printf 'skip  brand assets (%s)\n' "$brand"
elif out=$(sh brand/build.sh --check 2>&1); then ok "brand assets match brand/logo.svg"
else bad "brand assets:"; printf '%s\n' "$out" | sed 's/^/  /'; fi

exit "$fail"
