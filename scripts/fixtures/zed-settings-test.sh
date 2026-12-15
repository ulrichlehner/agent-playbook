#!/bin/sh
# Checks that devcontainer-check.sh fails, before it needs Docker, when devcontainer.json lacks the Zed settings of
# UPDATING.md 0.50.3: a project that skipped that step opened in VS Code and CI, but not in Zed.
#
#   sh scripts/fixtures/zed-settings-test.sh
set -eu
script="$PWD/kit/.agents/scripts/devcontainer-check.sh"; tpl="$PWD/kit/.devcontainer/devcontainer.json"
t="$(mktemp -d)"; trap 'rm -rf "$t"' EXIT
mkdir -p "$t/p/.devcontainer" "$t/bin"; cfg="$t/p/.devcontainer/devcontainer.json"
# A stand-in for Docker and the devcontainer CLI: reaching the CLI means the settings passed.
printf '#!/bin/sh\necho reached-start\n' > "$t/bin/docker"; cp "$t/bin/docker" "$t/bin/cli"; chmod +x "$t/bin/docker" "$t/bin/cli"
run() { (cd "$t/p" && CI='' PATH="$t/bin:$PATH" DEVCONTAINER_CLI="$t/bin/cli" sh "$script" 2>&1); }
fail=""
passes() { out="$(run)" && case "$out" in *reached-start*) return 0 ;; esac; fail="$fail $1:[$out]"; }
fails() { # fails <name> <text the message must hold>
  if out="$(run)"; then fail="$fail $1-passed"; return 0; fi
  case "$out" in *reached-start*) fail="$fail $1-started-anyway" ;; *"$2"*) ;; *) fail="$fail $1:[$out]" ;; esac
}
cp "$tpl" "$cfg"; passes template
grep -v '"runArgs"' "$tpl" > "$cfg"; fails no-runArgs '--user=root'
grep -v '"updateRemoteUserUID"' "$tpl" > "$cfg"; fails no-uid-setting 'updateRemoteUserUID'
sed 's/"updateRemoteUserUID": false/"updateRemoteUserUID": true/' "$tpl" > "$cfg"; fails uid-remapped 'updateRemoteUserUID'
sed 's|^  "runArgs".*|  // "runArgs": ["--user=root"],|' "$tpl" > "$cfg"; fails runArgs-in-comment '--user=root'
# Other spellings count: over several lines, next to other arguments, and as two arguments.
awk '/"runArgs"/ { print "  \"runArgs\": [\n    \"--init\",\n    \"--user=root\"\n  ],"; next } { print }' "$tpl" > "$cfg"; passes runArgs-multiline
sed 's/"--user=root"/"--init", "--user", "root"/' "$tpl" > "$cfg"; passes runArgs-two-arguments
# Without the shared login volume nothing flips owners; with Compose, runArgs does not exist.
grep -v 'agent-home,target\|"runArgs"\|"updateRemoteUserUID"' "$tpl" > "$cfg"; passes no-login-volume
sed 's/"build": {[^}]*}/"dockerComposeFile": "compose.yml"/; /"runArgs"/d' "$tpl" > "$cfg"; passes compose
[ -z "$fail" ] || { echo "zed settings:$fail"; exit 1; }
