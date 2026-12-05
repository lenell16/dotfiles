# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Repo Is

Declarative macOS configuration for `ZoBookPro` (Apple Silicon), applied with **mise bootstrap** from `bootstrap/`: Homebrew formulas, casks and fonts, CLIs, user configs (fish, git, SSH, starship, 1Password env), macOS preferences, the firewall, Touch ID sudo, hostname, DNS and the login shell. nix-darwin and Home Manager are gone; Determinate Nix is still installed for `nix shell` / `nix run`, but manages nothing. This setup is meant to become fleet's personal-Mac layer.

## Commands

| Command | What it does |
|---------|-------------|
| `mapply` | `mise run apply` in `bootstrap/`: packages, tools, `[dotfiles]` links, macOS settings, hooks |
| `mise run apply --dry-run` | Preview it (from `bootstrap/`) |
| `mise run upgrade` | Upgrade the Homebrew packages (from `bootstrap/`) |
| `ngc` | Nix garbage collect + delete old generations |

Use the tasks, not plain `mise bootstrap`: they put Homebrew's Ruby 3 on PATH for the third-party tap casks. The config needs mise 2026.11.16 or newer (`min_version`). If a tap cask fails with a GitHub 403, mise hit the anonymous API rate limit: rerun with `GITHUB_TOKEN=$(gh auth token)`.

## File Map

- `bootstrap/mise.toml` — the whole machine: Homebrew packages, hooks, `[dotfiles]` links, `[bootstrap.user]` login shell, `/etc/pam.d/sudo_local`, firewall, `[bootstrap.settings.macos]` preferences
- `bootstrap/tools.toml` — global Mise CLIs, symlinked to `~/.config/mise/conf.d/personal.toml` (edits apply immediately)
- `bootstrap/projects/tribble-ai.toml` — az, func and Infisical, symlinked to `~/Developer/repos/github.com/tribble-ai/mise.toml`
- `bootstrap/fish/config.fish` + `functions/` — fish config, aliases, abbreviations, functions (linked into `~/.config/fish/`)
- `bootstrap/git/` — `personal.gitconfig`, `work.gitconfig`, `gitalias.txt`, `ignore` (linked into `~/.config/git/`)
- `bootstrap/ssh/personal.conf` — SSH hosts (linked to `~/.ssh/config.d/personal`)
- `bootstrap/scripts/` — hooks: `post-dotfiles.sh` (git/SSH includes, Tribble trust, 1Password env), `inject-op-env.sh`, `install-workman.sh`, `system.sh` (hostname, Wi-Fi DNS)
- `home/` — DBHub configs only
- `scripts/` — one-off helpers (1Password sync, App Store list)

## Key Architecture Decisions

**Everything is declared in `bootstrap/`.** Never install Homebrew packages imperatively — declare them in `bootstrap/mise.toml` and run `mise run apply`. Don't run `mise bootstrap packages prune` without checking its dry run first.

**CLIs come from Mise.** Global CLIs are in `bootstrap/tools.toml`; Tribble's are in `bootstrap/projects/tribble-ai.toml`. eza, git, fish and 7-Zip come from Homebrew.

**User configs are `[dotfiles]` symlinks into `bootstrap/`.** Edit the repo file; changes are live. Files other tools write to (`~/.config/git/config`, `~/.ssh/config`, `~/.config/gh/config.yml`, `~/.config/broot/`) are plain files, not managed; `post-dotfiles.sh` only makes git and SSH include the managed parts.

**Determinate Nix stays, unmanaged.** Its daemon and shell hooks (`/etc/zshrc`, `/etc/bashrc`, `/etc/fish/conf.d/nix.fish`) come from the Determinate installer; `/nix/nix-installer repair hooks` restores them after a macOS update.

**1Password as SSH agent and secrets vault.** SSH keys live in 1Password; the Unix socket is symlinked to `~/.ssh/1password/agent.sock` (avoids path-with-spaces issue). The CLI is Homebrew's `/opt/homebrew/bin/op`. API keys come from `~/.config/op/env.fish`, resolved from `bootstrap/op/env.fish.tpl` by `mise run apply` or `refresh_api_keys`; `load_op_key` caches individual keys for 24h.

**Dual GitHub identities.** Git defaults to `lenell16` / Gmail and uses conditional
includes to select the work identity for `alonzotribble` and `tribble-ai` remotes.
SSH routing retains `github.com-personal` and `github.com-work` aliases for legacy remotes.

**Ghostty** is a Homebrew cask; its settings live in Ghostty's own config, not this repo.

## Adding Things

- **CLI tools** → `bootstrap/tools.toml` (global) or the project's own `mise.toml`
- **Config files** → a file under `bootstrap/` plus a `[dotfiles]` entry in `bootstrap/mise.toml`
- **Homebrew GUI apps (casks)** → `bootstrap/mise.toml` as `"brew-cask:<name>"`
- **Homebrew CLI tools** → `bootstrap/mise.toml` as `"brew:<name>"`
- **macOS preferences** → `[bootstrap.settings.macos]` in `bootstrap/mise.toml` (named keys, or raw `defaults` domains)
