#!/usr/bin/env bash
# Runs after mise bootstrap links the [dotfiles] (see bootstrap/mise.toml).
# ~/.config/git/config and ~/.ssh/config stay plain files that other tools edit
# (gh, origin, Prized, Docker Sandboxes); this only makes sure each includes
# the managed part. Safe to run repeatedly.
set -euo pipefail

# git: include personal.gitconfig (linked beside it)
git_config="$HOME/.config/git/config"
mkdir -p "$(dirname "$git_config")"
if ! grep -qs '^[[:space:]]*path = personal.gitconfig$' "$git_config"; then
  printf '[include]\n\tpath = personal.gitconfig\n' >>"$git_config"
  echo "post-dotfiles: added personal.gitconfig to $git_config"
fi

# git asks gh for GitHub HTTPS credentials (what `gh auth setup-git` writes,
# but through the mise shim so a gh update doesn't break the path).
helper="!$HOME/.local/share/mise/shims/gh auth git-credential"
for h in github.com gist.github.com; do
  if [ "$(git config --global --get-all "credential.https://$h.helper" | tail -n 1)" != "$helper" ]; then
    git config --global --unset-all "credential.https://$h.helper" || true
    git config --global --add "credential.https://$h.helper" ''
    git config --global --add "credential.https://$h.helper" "$helper"
    echo "post-dotfiles: gh is git's credential helper for $h"
  fi
done

# ssh: include config.d/personal (linked there) at the end
ssh_config="$HOME/.ssh/config"
if ! grep -qsx 'Include config.d/personal' "$ssh_config"; then
  printf '\nInclude config.d/personal\n' >>"$ssh_config"
  chmod 600 "$ssh_config"
  echo "post-dotfiles: added config.d/personal to $ssh_config"
fi

# Tribble's mise.toml (linked into the repos folder) needs trusting once.
tribble="$HOME/Developer/repos/github.com/tribble-ai/mise.toml"
[ -e "$tribble" ] && mise trust --quiet "$tribble"

# API keys for fish. A locked 1Password shouldn't fail the whole apply.
bash "$(dirname "$0")/inject-op-env.sh" || true
