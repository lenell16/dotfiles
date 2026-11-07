{ lib, config, ... }:
{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      cleanup = "zap";
      upgrade = true;
      extraFlags = [ "--force-cleanup" ];
    };

    taps = [
      "ahmedelgabri/tap"
      "anomalyco/tap"
      "atlassian/homebrew-acli"
      "lab421/tap"
      "saffsanity/sill"
      "supabase/tap"
    ];

    # Homebrew 6+ requires explicit trust for third-party taps (see docs.brew.sh/Tap-Trust).
    # nix-darwin does not yet expose `trusted` on tap/brew/cask entries; extraConfig appends to the Brewfile.
    extraConfig = ''
      tap "ahmedelgabri/tap", trusted: true
      tap "anomalyco/tap", trusted: true
      tap "atlassian/homebrew-acli", trusted: true
      tap "lab421/tap", trusted: true
      tap "saffsanity/sill", trusted: true
      tap "supabase/tap", trusted: true
    '';

    brews = [
      # CLI tools
      "atlassian/homebrew-acli/acli" # Atlassian CLI
      "mole" # Mac cleaning and optimization tool
      # "node@20"             # Node.js version 20 (now managed via Nix)
      "openssl@3" # SSL library
      "mas" # Mac App Store CLI

      # Database
      "supabase/tap/supabase" # Supabase CLI

      # Graphics libraries (required by other tools and node-canvas)
      "freetype" # Font rendering library (for node-canvas)
      "jpeg" # JPEG image manipulation library
      "librsvg" # SVG rendering library
      "pkgconf" # Package compiler and linker metadata toolkit
      "poppler" # PDF rendering library

      # "worktrunk" # Git worktree manager
      # "rtk" # CLI proxy to minimize LLM token consumption
    ];

    casks = [
      # Security & Password Management
      "1password-cli" # Official op binary (/opt/homebrew/bin/op); integrates with the desktop app
      "1kc-razer" # Razer keyboard configuration

      # System Utilities
      "balenaetcher" # USB image writer
      "macusb" # Bootable USB installer creator
      "macpacker" # Archive manager
      "lab421/tap/forel" # Forel
      "saffsanity/sill/sill" # Sill
      # Ad blocker
      "marta" # File manager
      "soundsource" # Audio control
      "workman" # Keyboard layout
      "yaak" # Terminal
      "conductor" # System management tool
      "thaw" # Menu bar manager (Thaw)
      # Terminal & Development
      "anomalyco/tap/hex"
      "orbstack" # Docker & Linux VM runtime
      "gitkraken" # Git client
      "gitkraken-cli" # Git CLI client
      "localcan" # Local development with public URLs and .local domains
      "t3-code" # AI coding application
      # "opencode-desktop" # OpenCode desktop application
      # "ollama"                     # Local LLM runner
      # "visual-studio-code@insiders" # Code editor
      "visual-studio-code"
      # "cursor"                     # AI-powered code editor
      "zed" # Modern code editor

      "google-chrome" # Browser

      # Productivity
      "chatgpt" # AI assistant
      # "claude" # AI assistant
      # "kap" # Screen recorder
      "slack" # Team communication
      # Media & Entertainment
      "nvidia-geforce-now" # Game streaming
      "calibre" # E-book management
      "ea" # Electronic Arts game launcher
      "steam" # Game platform
      # "mpv"                        # Video player (added as a replacement for nix version)

      # Currently not used but kept for reference
      # "runjs"                    # JavaScript playground
      # "altserver"                # iOS sideloading
      # "android-studio"           # Android development
      # "streamlink-twitch-gui"    # Twitch client
      # "tableplus"                # Database GUI
      # "hammerspoon"              # Automation tool
      # "karabiner-elements"       # Keyboard customizer
      # "obsidian"                 # Note-taking
    ];

    # masApps = {
    #   # Currently installed apps
    #   "1Password for Safari" = 1569813296;
    #   "Duplicate File Finder" = 1032755628;
    #   "Elmedia Video Player" = 1044549675;
    #   "Gemini 2" = 1090488118;
    #   "Hidden Bar" = 1452453066;
    #   "Is This Seat Taken" = 6747814605;
    #   "Reeder" = 6475002485;
    #   "Steam Link" = 1246969117;
    #   "Surfshark" = 1437809329;
    #   "TestFlight" = 899247664;
    # };
  };
}
