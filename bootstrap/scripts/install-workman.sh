#!/usr/bin/env bash
# Install the Workman keyboard layouts if they're missing. Homebrew dropped the
# workman cask, so this fetches mac/Workman.bundle from the upstream repo
# instead. Safe to run repeatedly: it does nothing when the bundle is present.
#
# Runs as a post-packages hook from bootstrap/mise.toml. Set WORKMAN_DEST to
# install somewhere else (for testing).
set -euo pipefail

# Last commit to touch mac/ upstream (2019-11-05). Bump to pick up changes.
rev=e8c42b09f2e84ef42fcf1673eda20a97dbca112c
dest=${WORKMAN_DEST:-/Library/Keyboard Layouts}
bundle="$dest/Workman.bundle"

if [ -f "$bundle/Contents/Resources/Workman.keylayout" ]; then
  echo "Workman: already installed at $bundle"
  exit 0
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "Workman: downloading github.com/workman-layout/Workman@${rev:0:7}"
curl -fsSL "https://codeload.github.com/workman-layout/Workman/tar.gz/$rev" |
  tar -xz -C "$tmp" --strip-components=2 "Workman-$rev/mac/Workman.bundle"

# /Library/Keyboard Layouts belongs to root.
as_root() {
  if [ -w "$dest" ] && { [ ! -e "$bundle" ] || [ -w "$bundle" ]; }; then
    "$@"
  else
    sudo "$@"
  fi
}
as_root mkdir -p "$dest"
as_root rm -rf "$bundle"
as_root cp -R "$tmp/Workman.bundle" "$bundle"

echo "Workman: installed $bundle"
echo "Workman: log out and back in, then add it in System Settings > Keyboard > Input Sources"
