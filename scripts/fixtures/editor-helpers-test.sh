#!/bin/sh
# Checks the dev container template and drop-stale-editor-helpers.sh (Zed support).
#
#   sh scripts/fixtures/editor-helpers-test.sh
#
# Template: Zed ignores containerUser and remaps node's uid even on macOS, so the template must start the container
# as root through runArgs and keep the uid. Script: stale VS Code helpers go, live ones and other settings stay.
set -eu
fail=""
tpl="$(grep -v '^[[:space:]]*//' kit/.devcontainer/devcontainer.json)"
printf '%s\n' "$tpl" | grep -q '"runArgs".*"--user=root"' || fail="$fail template-no-root-runArgs"
printf '%s\n' "$tpl" | grep -q '"updateRemoteUserUID": false' || fail="$fail template-remaps-uid"
script="$PWD/kit/.agents/scripts/drop-stale-editor-helpers.sh"
h="$(mktemp -d)"; trap 'rm -rf "$h"' EXIT
live="/tmp/vscode-remote-containers-live-$$.js"; : > "$live"
mkdir -p "$h/.docker"
printf '{\n  "auths": {},\n  "credsStore": "dev-containers-0a1b"\n}\n' > "$h/.docker/config.json"
HOME="$h" git config --global credential.helper '!f() { node /tmp/vscode-remote-containers-gone-1.js git-credential-helper $*; }; f'
HOME="$h" git config --global --add credential.helper "node $live"
HOME="$h" git config --global --add credential.helper store
HOME="$h" sh "$script" >/dev/null
helpers="$(HOME="$h" git config --global --get-all credential.helper)"
case "$helpers" in *gone-1*) fail="$fail stale-git-helper-kept" ;; esac
case "$helpers" in *"$live"*) ;; *) fail="$fail live-git-helper-removed" ;; esac
case "$helpers" in *store*) ;; *) fail="$fail other-git-helper-removed" ;; esac
grep -q credsStore "$h/.docker/config.json" && fail="$fail stale-docker-helper-kept"
command -v jq >/dev/null 2>&1 && { jq -e '.auths' "$h/.docker/config.json" >/dev/null 2>&1 || fail="$fail docker-config-broken"; }
rm -f "$live"
[ -z "$fail" ] || { echo "editor helpers:$fail"; exit 1; }
