#!/usr/bin/env bash
# Machine settings Mise has no section for: the hostname and Wi-Fi DNS. Runs as
# a hook from bootstrap/mise.toml; uses sudo only for a value that differs.
set -euo pipefail

name=ZoBookPro
for key in ComputerName HostName LocalHostName; do
  if [ "$(scutil --get "$key" 2>/dev/null || true)" != "$name" ]; then
    sudo scutil --set "$key" "$name"
    echo "system: $key = $name"
  fi
done

# Cloudflare, then Google
dns="1.1.1.1 8.8.8.8"
if networksetup -listallnetworkservices | grep -qx 'Wi-Fi'; then
  if [ "$(networksetup -getdnsservers Wi-Fi | tr '\n' ' ' | sed 's/ $//')" != "$dns" ]; then
    # shellcheck disable=SC2086
    sudo networksetup -setdnsservers Wi-Fi $dns
    echo "system: Wi-Fi DNS = $dns"
  fi
fi
