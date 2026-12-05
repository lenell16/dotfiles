# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Repo Is

Declarative macOS system configuration for `ZoBookPro` (Apple Silicon). Uses **nix-darwin** + **home-manager** as the primary config layer, with **mise bootstrap** managing Homebrew formulas and casks. The machine is migrating off Nix onto Mise piece by piece (see README's Mise migration list).

## Rebuild Commands

| Command | What it does |
|---------|-------------|
| `drs` | `sudo darwin-rebuild switch --flake ~/Work/github.com/lenell16/dotfiles` — rebuilds system (nix-darwin + home-manager) |
| `nup` | `nix flake update` — updates all flake inputs |
| `nck` | `nix flake check` — validates the flake |
| `nopt` | Optimizes the Nix store |
| `ngc` | Garbage collect + delete old generations |

Format Nix files with:
```
nix fmt
```
(uses `nixfmt-rfc-style` as configured in `flake.nix`)

Dev shell with Nix tooling (`nixfmt-rfc-style`, `nix-tree`, `nix-info`):
```
nix develop
```

## File Map

- `flake.nix` — root: inputs, `darwinConfigurations."ZoBookPro"`, shared `mkPkgs` helper
- `darwin/darwin.nix` — system-level config: hostname, DNS, shells, launchd agents, fonts, sudo Touch ID
- `darwin/brew.nix` — sets `homebrew.enable = false`; nix-darwin no longer runs `brew bundle`
- `bootstrap/mise.toml` — mise bootstrap config: all Homebrew formulas and casks, hooks, and the `[dotfiles]` links below. Apply with `mise run apply` from `bootstrap/` (the task supplies Ruby 3 for third-party taps); `mise run upgrade` upgrades them
- `bootstrap/tools.toml` — global Mise CLIs, symlinked to `~/.config/mise/conf.d/personal.toml` (edits apply immediately)
- `bootstrap/projects/tribble-ai.toml` — az, func and Infisical, symlinked to `~/Developer/repos/github.com/tribble-ai/mise.toml`
- `darwin/system-defaults.nix` — macOS preference knobs (Dock, Finder, trackpad, screenshots, etc.)
- `home/home.nix` — user environment: programs, shell, git, SSH, activation hooks
- `home/packages.nix` — `home.packages`: only Nix tooling (nixd, nixfmt, any-nix-shell) now
- `home/aliases.nix` — fish shell aliases, abbreviations, and quick-edit shortcuts (`nhome`, `ndarwin`, etc.)

## Key Architecture Decisions

**Homebrew is declared in `bootstrap/mise.toml`.** `drs` no longer installs, upgrades or removes Homebrew packages. Never install Homebrew packages imperatively — declare them in `bootstrap/mise.toml` and run `mise run apply`. Don't run `mise bootstrap packages prune` without checking its dry run first.

**CLIs come from Mise.** Global CLIs are in `bootstrap/tools.toml` (symlinked to `~/.config/mise/conf.d/personal.toml`); Tribble's az, func and Infisical are in `bootstrap/projects/tribble-ai.toml` (symlinked to `~/Developer/repos/github.com/tribble-ai/mise.toml`). `home/packages.nix` keeps only Nix tooling. Programs Home Manager configures (starship, zoxide, fzf, eza, yazi, neovim, gh, broot, difftastic, direnv) still come from Nix until their configs move.

**`nix.enable = false`.** Nix daemon is managed by the Determinate Systems installer, not nix-darwin. Do not change this.

**1Password as SSH agent and secrets vault.** SSH keys live in 1Password; the Unix socket is symlinked to `~/.ssh/1password/agent.sock` (avoids path-with-spaces issue). API keys are fetched from 1Password vault with a 24h local file cache via the `load_op_key` fish function.

**Dual GitHub identities.** Git defaults to `lenell16` / Gmail and uses conditional
includes to select the work identity for `alonzotribble` and `tribble-ai` remotes.
SSH routing retains `github.com-personal` and `github.com-work` aliases for legacy remotes.

**Ghostty is split.** Installed via Homebrew cask (works); `programs.ghostty` in home-manager is disabled due to build issues. Configure Ghostty settings through the cask, not home-manager.

## Adding Packages

- **CLI tools** → `bootstrap/tools.toml` (global) or the project's own `mise.toml`
- **Nix programs with config** → `home/home.nix` under `programs.*`
- **Homebrew GUI apps (casks)** → `bootstrap/mise.toml` as `"brew-cask:<name>"`
- **Homebrew CLI tools** → `bootstrap/mise.toml` as `"brew:<name>"`
- **System-level packages** → `darwin/darwin.nix` under `environment.systemPackages`
