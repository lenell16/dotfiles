{ ... }:
{
  # Homebrew packages moved to mise bootstrap: see bootstrap/mise.toml and run
  # `mise run apply` from that folder. nix-darwin no longer runs `brew bundle`
  # on rebuild, so it neither installs, upgrades nor removes anything.
  # Homebrew itself stays installed, and darwin.nix still puts /opt/homebrew on
  # the profile and PKG_CONFIG_PATH.
  homebrew.enable = false;
}
