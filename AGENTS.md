# AGENTS.md

Guidance for coding agents working in this repo.

## What this repo is

Declarative macOS configuration for `ZoBookPro` (Apple Silicon), applied with
**mise bootstrap** from `bootstrap/`: Homebrew formulas and casks, fonts, CLIs,
user configs (fish, git, SSH, starship, 1Password env), macOS preferences, the
firewall, Touch ID sudo, hostname, DNS and the login shell. Determinate Nix is
still installed for `nix shell` / `nix run`, but manages nothing. This setup is
meant to become fleet's personal-Mac layer.

## Commands

| Command | What it does |
|---------|-------------|
| `mapply` | `mise run apply` in `bootstrap/`: packages, tools, `[dotfiles]` links, macOS settings, hooks |
| `mise run apply --dry-run` | Preview it (from `bootstrap/`) |
| `mise run upgrade` | Upgrade the Homebrew packages (from `bootstrap/`) |
| `mise run prune --dry-run` | Preview removing formulas no longer declared; add `-m brew-cask` for casks (from `bootstrap/`) |
| `ngc` | Nix garbage collect + delete old generations |

Use the tasks, not plain `mise bootstrap`: they put Homebrew's Ruby 3 on PATH
for the third-party tap casks. The config needs mise 2026.11.16 or newer
(`min_version`). If a tap cask fails with a GitHub 403, mise hit the anonymous
API rate limit: rerun with `GITHUB_TOKEN=$(gh auth token)`.

## File map

- `bootstrap/mise.toml` — the whole machine: Homebrew packages, hooks, `[dotfiles]` links, `[bootstrap.user]` login shell, `/etc/pam.d/sudo_local`, firewall, `[bootstrap.settings.macos]` preferences
- `bootstrap/tools.toml` — global Mise CLIs, linked to `~/.config/mise/conf.d/personal.toml` (edits apply immediately)
- `bootstrap/projects/tribble-ai.toml` — az, func and Infisical, linked to `~/Developer/repos/github.com/tribble-ai/mise.toml`
- `bootstrap/fish/config.fish` + `functions/` — fish config, aliases, abbreviations, functions (linked into `~/.config/fish/`)
- `bootstrap/git/` — `personal.gitconfig`, `work.gitconfig`, `ignore` (linked into `~/.config/git/`)
- `bootstrap/ssh/personal.conf` — SSH hosts (linked to `~/.ssh/config.d/personal`)
- `bootstrap/starship.toml` — prompt (linked to `~/.config/starship.toml`)
- `bootstrap/op/env.fish.tpl` — 1Password references for fish's API keys
- `bootstrap/scripts/` — hooks: `install-workman.sh`, `install-openmono.sh` and `link-docker.sh` (post-packages), `post-dotfiles.sh` (git/SSH includes, Tribble trust, then `inject-op-env.sh`), `system.sh` (hostname, Wi-Fi DNS)
- `scripts/` — one-off helper that writes Presenton DB URLs for copying into 1Password (output goes to the git-ignored `secrets/`)

## Key decisions

**Everything is declared in `bootstrap/`.** Never install Homebrew packages
imperatively: declare them in `bootstrap/mise.toml` and run `mise run apply`.
Removing a package from the config doesn't uninstall it; that takes
`mise run prune`, and only after checking its dry run. Prune skips casks that
were installed before mise managed them; those need `brew uninstall --cask`.

**CLIs come from Mise.** Global CLIs are in `bootstrap/tools.toml`; Tribble's
are in `bootstrap/projects/tribble-ai.toml`. git, eza, fish and 7-Zip come
from Homebrew.

**User configs are `[dotfiles]` symlinks into `bootstrap/`.** Edit the repo
file; changes are live. Files other tools write to (`~/.config/git/config`,
`~/.ssh/config`, `~/.config/gh/config.yml`, `~/.config/broot/`) are plain files,
not managed; `post-dotfiles.sh` only makes git and SSH include the managed parts.

**Things with no Homebrew cask are hooks.** The Workman keyboard layout and the
OpenMono fonts are fetched from GitHub by post-packages hooks, pinned to a
revision or release and skipped when already installed.

**Docker is Kiri.** The Kiri cask provides the engine and the `docker` CLI.
`link-docker.sh` links `/usr/local/bin/docker` into `Kiri.app` for every shell;
fish also has `~/.kiri/bin` (from `kiri setup`) on PATH for the `kiri` command.
The current Docker context is usually `devbox`; use `--context kiri` for local
containers.

**Determinate Nix stays, unmanaged.** Its daemon and shell hooks (`/etc/zshrc`,
`/etc/bashrc`, `/etc/fish/conf.d/nix.fish`) come from the Determinate
installer; `/nix/nix-installer repair hooks` restores them after a macOS update.

**1Password holds the secrets.** The CLI is Homebrew's `/opt/homebrew/bin/op`.
API keys come from `~/.config/op/env.fish`, which fish sources at startup;
`inject-op-env.sh` resolves it from `bootstrap/op/env.fish.tpl` during
`mise run apply`, and the `refresh_api_keys` fish function runs that script on
demand. Shells never call `op` at startup.

**SSH keys are files in `~/.ssh`.** Git and the `github.com-personal` /
`github.com-work` SSH aliases use `~/.ssh/Github` and `~/.ssh/tribble-github`
(copies of keys kept in 1Password). The 1Password SSH agent isn't wired into
SSH config.

**Dual GitHub identities.** Git defaults to `lenell16` and uses conditional
includes (`work.gitconfig`) for `alonzotribble` and `tribble-ai` remotes. In
fish, `gh` switches accounts the same way when you change repos;
`gh-resync-account` forces a re-check.

**Ghostty** is a Homebrew cask; its settings live in Ghostty's own config, not
this repo. Editor and terminal fonts are set in each app.

## Adding things

- **CLI tools** → `bootstrap/tools.toml` (global) or the project's own `mise.toml`
- **Config files** → a file under `bootstrap/` plus a `[dotfiles]` entry in `bootstrap/mise.toml`
- **Homebrew GUI apps (casks)** → `bootstrap/mise.toml` as `"brew-cask:<name>"` (third-party taps as `"brew-cask:<user>/<tap>/<name>"`)
- **Homebrew CLI tools** → `bootstrap/mise.toml` as `"brew:<name>"`
- **Something with no cask** → a script in `bootstrap/scripts/` run from a `[bootstrap.hooks]` entry
- **macOS preferences** → `[bootstrap.settings.macos]` in `bootstrap/mise.toml` (named keys, or raw `defaults` domains)
