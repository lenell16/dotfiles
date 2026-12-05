#!/usr/bin/env bash
# Resolve the op:// references in ~/.config/op/env.fish.tpl into
# ~/.config/op/env.fish, which fish sources at startup (config.fish). Runs from
# the post-dotfiles hook, so shells never call `op` themselves; the
# refresh_api_keys fish function runs it on demand.
#
# Needs 1Password unlocked. When it isn't, the existing env.fish stays as is
# and the script exits 1.
set -euo pipefail

tpl="$HOME/.config/op/env.fish.tpl"
out="$HOME/.config/op/env.fish"

if [ ! -f "$tpl" ]; then
  echo "inject-op-env: missing $tpl" >&2
  exit 1
fi

op_bin=""
for candidate in /opt/homebrew/bin/op /usr/local/bin/op; do
  if [ -x "$candidate" ]; then
    op_bin="$candidate"
    break
  fi
done
if [ -z "$op_bin" ]; then
  echo "inject-op-env: op not found (install 1password-cli); leaving $out unchanged" >&2
  exit 1
fi

tmp=$(mktemp "$HOME/.config/op/env.fish.tmp.XXXXXX")
if "$op_bin" inject --in-file "$tpl" --out-file "$tmp" 2>/dev/null; then
  chmod 600 "$tmp"
  mv -f "$tmp" "$out"
  echo "inject-op-env: wrote $out"
else
  rm -f "$tmp"
  echo "inject-op-env: op inject failed (1Password locked?); leaving $out unchanged" >&2
  exit 1
fi
