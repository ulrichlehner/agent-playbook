#!/bin/sh
# Build every brand asset (wordmarks, social preview, icons, favicons) from brand/logo.svg.
#
#   sh brand/build.sh            write the assets to docs/assets/
#   sh brand/build.sh --check    exit 1 if the assets are out of date (CI runs this)
#
# Installs the pinned tools from brand/requirements.txt into a cache folder on first use.
set -eu
dir="$(cd "$(dirname "$0")" && pwd)"
venv="${XDG_CACHE_HOME:-$HOME/.cache}/agent-playbook-brand"
stamp="$venv/.requirements"
if [ ! -x "$venv/bin/python" ] || ! cmp -s "$dir/requirements.txt" "$stamp"; then
  python3 -m venv "$venv"
  "$venv/bin/pip" install --quiet --disable-pip-version-check -r "$dir/requirements.txt"
  cp "$dir/requirements.txt" "$stamp"
fi
exec "$venv/bin/python" -I "$dir/build.py" "$@"
