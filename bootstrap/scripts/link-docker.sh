#!/usr/bin/env bash
# Link /usr/local/bin/docker to Kiri's docker so every shell, script and GUI
# app finds it, not just fish (which has ~/.kiri/bin on PATH). [bootstrap.files]
# can't make links, so this runs as a post-packages hook from
# bootstrap/mise.toml, after the Kiri cask is installed. Safe to run
# repeatedly: it does nothing when the link is already right.
set -euo pipefail

target=/Applications/Kiri.app/Contents/Resources/bin/docker
link=/usr/local/bin/docker

if [ ! -x "$target" ]; then
  echo "link-docker: $target is missing (is the Kiri cask installed?); skipping" >&2
  exit 0
fi

if [ "$(readlink "$link" 2>/dev/null)" = "$target" ]; then
  echo "link-docker: $link already points at Kiri"
  exit 0
fi

# /usr/local/bin belongs to root. Replace a stale link (like OrbStack's), but
# never a real file someone else installed.
if [ -e "$link" ] && [ ! -L "$link" ]; then
  echo "link-docker: $link is a regular file, not a link; leaving it alone" >&2
  exit 0
fi

sudo mkdir -p "$(dirname "$link")"
sudo ln -sfn "$target" "$link"
echo "link-docker: linked $link -> $target"
