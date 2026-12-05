{ pkgs, ... }:

{
  # The other CLIs moved to Mise: global ones in bootstrap/tools.toml, Tribble's
  # (az, func, Infisical) in bootstrap/projects/tribble-ai.toml, native build
  # libraries to Homebrew in bootstrap/mise.toml. These stay until Nix goes.
  home.packages = with pkgs; [
    any-nix-shell # Use nix shell with fish
    nixd # Nix language server
    nixpkgs-fmt # Nix formatter
    nixfmt-rfc-style # RFC 166 compliant Nix formatter
  ];
}
