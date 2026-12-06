#!/bin/sh
# Build every brand asset (wordmarks, social preview, icons, favicons) from brand/logo.svg.
#
#   sh brand/build.sh            write the assets to docs/assets/
#   sh brand/build.sh --check    exit 1 if the assets are out of date (CI runs this)
#
# Installs the pinned tools from brand/requirements.txt into a cache folder on first use, but only inside a
# container or CI: tools never go on the host. On the host it runs itself in the dev container through ./agent.
set -eu
dir="$(cd "$(dirname "$0")" && pwd)"
in_container() { [ -f /.dockerenv ] || [ -f /run/.containerenv ] || [ -n "${AGENT_SANDBOX:-}" ] || [ -n "${CI:-}" ]; }
if ! in_container; then
  [ -x "$dir/../agent" ] || { echo "Run this in the dev container: ./agent sh brand/build.sh" >&2; exit 3; }
  cd "$dir/.." && exec ./agent sh brand/build.sh "$@"
fi
venv="${XDG_CACHE_HOME:-$HOME/.cache}/agent-playbook-brand"
stamp="$venv/.requirements"
if [ ! -x "$venv/bin/python" ] || ! cmp -s "$dir/requirements.txt" "$stamp"; then
  python3 -m venv "$venv"
  "$venv/bin/pip" install --quiet --disable-pip-version-check -r "$dir/requirements.txt"
  cp "$dir/requirements.txt" "$stamp"
fi
exec "$venv/bin/python" -I -B "$dir/build.py" "$@"
