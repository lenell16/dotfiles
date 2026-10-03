{
  inputs,
  config,
  pkgs,
  lib,
  ...
}:

let
  # Pinned nixpkgs for packages with cache issues
  pkgs-pinned = import inputs.nixpkgs-pinned {
    system = pkgs.stdenv.hostPlatform.system;
    config = {
      allowUnfree = true;
      allowBroken = true;
    };
  };
in
{
  home.packages = with pkgs; [
    # Nix tools
    any-nix-shell # Use nix shell with fish
    nixd # Nix language server
    nixpkgs-fmt # Nix formatter
    nixfmt-rfc-style # RFC 166 compliant Nix formatter

    # Cloud & DevOps
    (azure-cli.withExtensions [
      azure-cli-extensions.application-insights
      azure-cli-extensions.azure-devops
    ]) # Azure command line
    pkgs-pinned.azure-functions-core-tools # Azure Functions development (pinned for cache hit)
    infisical # Secrets management

    # Development tools
    grpc-tools # gRPC Node.js tools (includes protoc + plugins)
    jdk21 # OpenJDK 21
    node-pre-gyp # Binary deployment tool for C++ addons
    turbo # Monorepo tool
    uv # Python package installer
    postgresql_14 # PostgreSQL client tools (psql, pg_dump, etc.)

    # System utilities
    curl # Data transfer tool
    fd # Alternative to find
    ripgrep # Fast grep replacement
    # raycast # App launcher
    starship # Cross-shell prompt (used by fish integration)

    # Media
    iina # Media player
    yt-dlp # YouTube downloader

    # black           # Python formatter
    # cargo           # Rust package manager
    # cloudflared     # Cloudflare tunnels
    deno # JavaScript runtime
    # ffmpeg          # Media processing
    pnpm # Package manager (nodePackages.* removed from nixpkgs)
    nodejs_20 # Node.js v20 LTS with npm
    # overmind        # Process manager
    pkg-config # Build tooling for native addons
    cairo # Graphics library required by node-canvas
    pango # Text layout library
    pixman # Pixel manipulation library
    libpng # PNG support
    glib # GNOME base library (pango dep)
    fontconfig # Font configuration discovery
    libjpeg # JPEG support
    giflib # GIF support
    # unison-ucm      # File sync
    # xplr            # File explorer
  ];
}
