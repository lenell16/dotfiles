# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Repo Is

Declarative macOS system configuration for `ZoBookPro` (Apple Silicon). **mise bootstrap** (`bootstrap/`) manages Homebrew formulas and casks, CLIs, and user configs (fish, git, SSH, starship, 1Password env). **nix-darwin** still manages macOS settings, fonts, Touch ID sudo, DNS, hostname and the login shell; it's the last piece to migrate (see README's Mise migration list). Home Manager is gone.

## Rebuild Commands

| Command | What it does |
|---------|-------------|
| `mapply` | `mise run apply` in `bootstrap/` — Homebrew packages, CLIs, `[dotfiles]` links and hooks |
| `drs` | `sudo darwin-rebuild switch --flake ~/Work/github.com/lenell16/dotfiles` — rebuilds nix-darwin |
| `nup` | `nix flake update` — updates all flake inputs |
| `nck` | `nix flake check` — validates the flake |
| `nopt` | Optimizes the Nix store |
| `ngc` | Garbage collect + delete old generations |

Format Nix files with:
```
nix fmt
```
(uses `nixfmt` as configured in `flake.nix`)

Dev shell with Nix tooling (`nixfmt`, `nix-tree`, `nix-info`):
```
nix develop
```

## File Map

- `flake.nix` — root: nixpkgs + nix-darwin inputs, `darwinConfigurations."ZoBookPro"`
- `darwin/darwin.nix` — system-level config: hostname, DNS, shells, fonts, sudo Touch ID, Nix tooling packages
- `darwin/brew.nix` — sets `homebrew.enable = false`; nix-darwin no longer runs `brew bundle`
- `bootstrap/mise.toml` — mise bootstrap config: all Homebrew formulas and casks, hooks, and the `[dotfiles]` links below. Apply with `mise run apply` from `bootstrap/` (the task supplies Ruby 3 for third-party taps); `mise run upgrade` upgrades them
- `bootstrap/tools.toml` — global Mise CLIs, symlinked to `~/.config/mise/conf.d/personal.toml` (edits apply immediately)
- `bootstrap/projects/tribble-ai.toml` — az, func and Infisical, symlinked to `~/Developer/repos/github.com/tribble-ai/mise.toml`
- `darwin/system-defaults.nix` — macOS preference knobs (Dock, Finder, trackpad, screenshots, etc.)
- `bootstrap/fish/config.fish` + `functions/` — fish config, aliases, abbreviations, functions (linked into `~/.config/fish/`)
- `bootstrap/git/` — `personal.gitconfig`, `work.gitconfig`, `gitalias.txt`, `ignore` (linked into `~/.config/git/`)
- `bootstrap/ssh/personal.conf` — SSH hosts (linked to `~/.ssh/config.d/personal`)
- `bootstrap/scripts/` — hooks: `post-dotfiles.sh` (git/SSH includes, Tribble trust, 1Password env), `inject-op-env.sh`, `install-workman.sh`
- `home/` — DBHub configs only

## Key Architecture Decisions

**Homebrew is declared in `bootstrap/mise.toml`.** `drs` no longer installs, upgrades or removes Homebrew packages. Never install Homebrew packages imperatively — declare them in `bootstrap/mise.toml` and run `mise run apply`. Don't run `mise bootstrap packages prune` without checking its dry run first.

**CLIs come from Mise.** Global CLIs are in `bootstrap/tools.toml` (symlinked to `~/.config/mise/conf.d/personal.toml`); Tribble's az, func and Infisical are in `bootstrap/projects/tribble-ai.toml` (symlinked to `~/Developer/repos/github.com/tribble-ai/mise.toml`). Nix tooling (nixd, nixfmt, any-nix-shell) is in `darwin/darwin.nix`.

**User configs are `[dotfiles]` symlinks into `bootstrap/`.** Edit the repo file; changes are live. Files other tools write to (`~/.config/git/config`, `~/.ssh/config`, `~/.config/gh/config.yml`, `~/.config/broot/`) are plain files, not managed; `post-dotfiles.sh` only makes git and SSH include the managed parts. `config.fish` (not `conf.d`) holds the fish setup because nix-darwin's `/etc/fish/config.fish` resets PATH after `conf.d` runs.

**`nix.enable = false`.** Nix daemon is managed by the Determinate Systems installer, not nix-darwin. Do not change this.

**1Password as SSH agent and secrets vault.** SSH keys live in 1Password; the Unix socket is symlinked to `~/.ssh/1password/agent.sock` (avoids path-with-spaces issue). API keys are fetched from 1Password vault with a 24h local file cache via the `load_op_key` fish function.

**Dual GitHub identities.** Git defaults to `lenell16` / Gmail and uses conditional
includes to select the work identity for `alonzotribble` and `tribble-ai` remotes.
SSH routing retains `github.com-personal` and `github.com-work` aliases for legacy remotes.

**Ghostty** is a Homebrew cask; its settings live in Ghostty's own config, not this repo.

## Adding Packages

- **CLI tools** → `bootstrap/tools.toml` (global) or the project's own `mise.toml`
- **Config files** → a file under `bootstrap/` plus a `[dotfiles]` entry in `bootstrap/mise.toml`
- **Homebrew GUI apps (casks)** → `bootstrap/mise.toml` as `"brew-cask:<name>"`
- **Homebrew CLI tools** → `bootstrap/mise.toml` as `"brew:<name>"`
- **System-level packages** → `darwin/darwin.nix` under `environment.systemPackages` (Nix tooling only)
