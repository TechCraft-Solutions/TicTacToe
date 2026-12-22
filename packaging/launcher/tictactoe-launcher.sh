#!/bin/sh
#
# tictactoe-launcher.sh - the `tictactoe` entry point of the Linux and macOS
# packages.
#
# The Forge runtime boots an app from `<app-data>/schemas_db/<slug>/` (the
# installed layout) or from a development checkout linked into that path. The
# packaged content therefore has to exist in the user's data directory before
# the binary starts: this launcher copies it there once per packaged version.
#
# Layouts this script is installed in:
#   Linux (deb):        <prefix>/bin/tictactoe
#                       <prefix>/lib/tictactoe/tictactoe-bin
#                       <prefix>/share/tictactoe/{schemas_db,content-version}
#   Linux (AppImage):   $APPDIR/usr/bin/tictactoe ... same relative layout
#   macOS (.app):       TicTacToe.app/Contents/MacOS/TicTacToe
#                       TicTacToe.app/Contents/MacOS/tictactoe-bin
#                       TicTacToe.app/Contents/Resources/{schemas_db,content-version}
#
# Collected user data is never overwritten: only definitions are refreshed,
# and shipped seed rows are copied where the user has no file yet.

set -eu

self_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

bin=$self_dir/tictactoe-bin
if [ ! -x "$bin" ]; then
  bin=$self_dir/../lib/tictactoe/tictactoe-bin
fi
share=$self_dir/../share/tictactoe
if [ ! -d "$share" ] && [ -d "$self_dir/../Resources" ]; then
  share=$self_dir/../Resources
fi

data_home=${XDG_DATA_HOME:-$HOME/.local/share}
app_data=$data_home/com.tcs.tictactoe

# The deployment hub is deployment-owned: a package that carries one replaces
# it, a package without one removes a stale credential (an upgrade must not
# keep talking to the old hub). The user's own hub.json is untouched.
if [ -f "$share/hub.env" ]; then
  mkdir -p "$app_data"
  cp "$share/hub.env" "$app_data/hub.env"
  chmod 600 "$app_data/hub.env"
else
  rm -f "$app_data/hub.env"
fi

# A content-free package (content_mode: hub) pulls its whole tree on first
# run; there is nothing to seed.
if [ ! -f "$share/schemas_db/tictactoe/manifest.json" ]; then
  exec "$bin" "$@"
fi

version=$(cat "$share/content-version" 2>/dev/null || printf 'unknown')
current=$(cat "$app_data/content-version" 2>/dev/null || true)

seed=0
if [ ! -f "$app_data/schemas_db/tictactoe/manifest.json" ]; then
  seed=1
elif [ "$current" != "$version" ]; then
  seed=1
fi
if [ -L "$app_data" ]; then
  # A development checkout owns this path; never copy into it.
  seed=0
fi

if [ "$seed" = 1 ]; then
  mkdir -p "$app_data/schemas_db"
  # Everything the user does not have yet: definitions and the shipped seed rows.
  cp -Rn "$share/schemas_db/." "$app_data/schemas_db/"
  # Refresh the app definitions on upgrade; data/ is never overwritten.
  for collection in manifest.json models screens shells widgets workflows logic; do
    if [ -e "$share/schemas_db/tictactoe/$collection" ]; then
      cp -R "$share/schemas_db/tictactoe/$collection" "$app_data/schemas_db/tictactoe/"
    fi
  done
  if [ -d "$share/schemas_db/forge" ]; then
    cp -R "$share/schemas_db/forge/." "$app_data/schemas_db/forge/"
  fi
  printf '%s\n' "$version" >"$app_data/content-version"
fi

exec "$bin" "$@"
