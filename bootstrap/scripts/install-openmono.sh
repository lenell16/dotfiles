#!/usr/bin/env bash
# Install the OpenMono and OpenMono Nerd fonts if they're missing. There's no
# Homebrew cask yet, so this fetches the release zips from
# github.com/anomalyco/openmono and copies their TTFs into ~/Library/Fonts.
# Safe to run repeatedly: it does nothing when this version is present.
#
# Runs as a post-packages hook from bootstrap/mise.toml. Set OPENMONO_DEST to
# install somewhere else (for testing).
set -euo pipefail

# Bump to pick up a new release; the next run installs it over the old files.
version=1.001
dest=${OPENMONO_DEST:-$HOME/Library/Fonts}
stamp="$dest/.openmono-version"

if [ "$(cat "$stamp" 2>/dev/null)" = "$version" ]; then
  echo "OpenMono: $version already installed in $dest"
  exit 0
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$dest"

for family in OpenMono OpenMonoNerd; do
  echo "OpenMono: downloading $family $version"
  curl -fsSL -o "$tmp/$family.zip" \
    "https://github.com/anomalyco/openmono/releases/download/v$version/$family-$version.zip"
  unzip -q -o "$tmp/$family.zip" "$family-$version/ttf/*.ttf" -d "$tmp"
  cp "$tmp/$family-$version"/ttf/*.ttf "$dest/"
done

echo "$version" >"$stamp"
echo "OpenMono: installed $version in $dest"
