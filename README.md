# dotfiles

Declarative macOS system configuration for `ZoBookPro` (Apple Silicon).

## Stack

- **mise bootstrap** ([`bootstrap/`](bootstrap/)) — everything: Homebrew formulas, casks and fonts, CLIs, the fish, git, SSH and other user configs, macOS preferences, the firewall, Touch ID sudo, hostname, DNS and the login shell. Apply with `mise run apply` from `bootstrap/` (or `mapply` anywhere). Needs mise 2026.11.16 or newer.
- **Determinate Nix** — still installed for `nix shell` and `nix run`, but manages nothing. nix-darwin and Home Manager are gone.

## Quick start

| Alias | Command |
|-------|---------|
| `mapply` | `mise run apply` in `bootstrap/` |
| `ngc` | Nix garbage collect + delete old generations |

From `bootstrap/`: `mise run apply --dry-run` previews, `mise run upgrade` upgrades the Homebrew packages. If a third-party tap cask fails with a GitHub 403, rerun with `GITHUB_TOKEN=$(gh auth token)` (mise hit the anonymous API rate limit).

## Repo structure

```
bootstrap/mise.toml  # the machine: Homebrew packages, hooks, [dotfiles] links, login shell, sudo_local, firewall, macOS preferences
bootstrap/tools.toml # global Mise CLIs
bootstrap/projects/  # tool configs linked into project folders (Tribble)
bootstrap/fish/      # config.fish and functions/
bootstrap/git/       # personal and work identities, gitalias, global ignore
bootstrap/ssh/       # SSH hosts (~/.ssh/config.d/personal)
bootstrap/scripts/   # bootstrap hooks: Workman, git/SSH includes, 1Password env, hostname and DNS
home/                # DBHub configs (see Local DBHub)
scripts/             # one-off scripts (e.g. 1Password URL sync)
```

## Mise migration list

ZoBookPro moved off Nix onto the Mise setup in [`bootstrap/`](bootstrap/) in
five steps (December 2026): Homebrew packages, then CLIs, then configs, then
system settings, ending with nix-darwin uninstalled. That setup is now the basis
for a fleet personal-Mac definition. Where everything went:

| Now in | What | Notes |
| --- | --- | --- |
| [`bootstrap/tools.toml`](bootstrap/tools.toml), linked to `~/.config/mise/conf.d/personal.toml` | Node.js 24, `pnpm`, `fd`, `ripgrep`, `jq`, `lazygit`, `yt-dlp`, `ffmpeg`, `deno`, starship, zoxide, fzf, broot, `gh`, yazi, neovim, difftastic | Global defaults; a repo's own `mise.toml` overrides them. In fish, Mise's `node` comes before Vite+'s. `yt-dlp` needs `ffmpeg` to merge formats and `deno` for YouTube's JS challenges (Nix's `yt-dlp` bundled both). |
| [`bootstrap/projects/tribble-ai.toml`](bootstrap/projects/tribble-ai.toml), linked to `~/Developer/repos/github.com/tribble-ai/mise.toml` | Azure CLI (`az`), Azure Functions Core Tools (`func`), Infisical | Applies to every clone under that folder without adding a file to the team's repos. DS9 uses none of the `application-insights` or `azure-devops` extensions, so they're dropped. |
| Homebrew ([`bootstrap/mise.toml`](bootstrap/mise.toml)) | `git`, `eza`, `sevenzip`; cairo, pango, pixman, libpng, glib, fontconfig, giflib, pkgconf | eza has no macOS binaries for Mise; 7-Zip's `7zz` is for yazi's archive previews. The libraries are for node-canvas, and `PKG_CONFIG_PATH` points at `/opt/homebrew`. |
| [`bootstrap/fish/`](bootstrap/fish/) | `config.fish`, functions (`y`, `lg`, `mcd`, `load_op_key`, `refresh_api_keys`, ...) | Linked into `~/.config/fish/`. Replaces Home Manager's generated config, aliases and abbreviations; `nhome`, `naliases`, `npackages`, `nbrew`, `nhlg` and the `nix-env` abbreviations are gone, and `nboot`, `ntools`, `nfish` and `mapply` are new. |
| [`bootstrap/git/`](bootstrap/git/), [`bootstrap/ssh/`](bootstrap/ssh/) | Git identities, gitalias, global ignore; SSH hosts | `~/.config/git/config` and `~/.ssh/config` are plain files that `gh`, `origin`, Prized and Docker Sandboxes can edit; a hook makes them include `personal.gitconfig` and `config.d/personal`. |
| [`bootstrap/starship.toml`](bootstrap/starship.toml), [`bootstrap/op/env.fish.tpl`](bootstrap/op/env.fish.tpl), `home/dbhub.toml` | Prompt, 1Password API key references, DBHub | `mise run apply` resolves the API keys into `~/.config/op/env.fish` (Home Manager's activation used to). |
| Plain files | `~/.config/gh/config.yml`, `~/.config/broot/` | Their tools own them now. |
| Project `package.json` | `turbo`, `grpc-tools`, `node-pre-gyp` | DS9 already declares `turbo` and `grpc-tools`; native addons bring `node-pre-gyp`. |
| Project `mise.toml` | Supabase CLI | Knowhere pins it. |
| Removed | JDK 21, Atlassian CLI (`acli`), Nix's `curl`, direnv and nix-direnv, Neovim's Ruby and Python providers, man-db | No project used JDK 21 or an `.envrc`. `curl` and `man` are macOS's own. |
| Unchanged | `uv` | The standalone copy in `~/.local/bin`, outside both Nix and Mise. |
| [`bootstrap/mise.toml`](bootstrap/mise.toml) | Login shell (Homebrew fish), Touch ID sudo (`/etc/pam.d/sudo_local` with Homebrew's `pam-reattach`), firewall, Dock, Finder, trackpad, keyboard, screenshot and login-window preferences, fonts (Fira Code, Fira Mono, Input, Monaspace, Fira Mono and JetBrains Mono Nerd Fonts) | `[bootstrap.user]`, `[bootstrap.files]`, `[bootstrap.macos.firewall]`, `[bootstrap.settings.macos]` and font casks. The Powerline font collection has no cask and was dropped. |
| [`bootstrap/scripts/system.sh`](bootstrap/scripts/system.sh) | Hostname (`ZoBookPro`), Wi-Fi DNS (1.1.1.1, 8.8.8.8) | Mise has no section for these. |
| Removed | nix-darwin, Home Manager, the flake; `any-nix-shell`, `nixd`, `nixfmt`, `nixpkgs-fmt`; nix-darwin's copy of `op` in `/usr/local/bin` | The flake is in git history (before this step's commit). Homebrew's `op` is the 1Password CLI. |

`/etc/shells`, `/etc/zshrc`, `/etc/bashrc` and `/etc/zprofile` are macOS's own
again, with Determinate Nix's hooks; `/nix/nix-installer repair hooks` puts
those back after a macOS update.

On fresh fleet Macs, [Fleet Bootstrap](https://github.com/lenell16/fleet/blob/HEAD/docs/bootstrap.md)
provisions host packages and apps and deploys global Mise tool fragments. Its
macOS fragment already includes Node, `fd`, `ripgrep`, and `yt-dlp`. Its macOS
layer refused to run on a nix-darwin host; with nix-darwin gone, ZoBookPro's
`bootstrap/` can become fleet's `mise.personal.toml` layer.

## Local DBHub

OrbStack runs the local DBHub HTTP service from the files beside
`home/dbhub.toml`. It connects to the host-published `ds9-postgres` database
through `host.docker.internal:5432` and listens only on the Mac loopback
interface.

Load the 1Password-backed shell environment, then start or update it:

```sh
docker compose -f home/dbhub-compose.yaml up -d
```

Endpoints:

- MCP: `http://127.0.0.1:18081/mcp`
- Workbench: `http://127.0.0.1:18081/`
- Health: `http://127.0.0.1:18081/healthz`

Useful operations:

```sh
docker compose -f home/dbhub-compose.yaml ps
docker compose -f home/dbhub-compose.yaml logs --tail 100
docker compose -f home/dbhub-compose.yaml pull
docker compose -f home/dbhub-compose.yaml up -d
docker compose -f home/dbhub-compose.yaml down
```

The Compose project does not own the PostgreSQL container or its data volume.
Stopping or removing DBHub therefore does not modify the local database.
`tribble-local` is read-only at the tool layer; mutations require deliberately
selecting `tribble-local-write`.

### Tribble production and staging DBHub

`home/dbhub-tribble-compose.yaml` runs a separate, loopback-only DBHub service
for the Tribble production and staging databases. Both sources connect through
their SSH bastions. Each environment exposes read-only SQL and object-search
tools plus a deliberately named `-write` SQL alias. Results are capped at 100
rows; the write suffix is a selection guard, not an authorization boundary.

The service expects `TRIBBLE_PROD_DB_PASSWORD` and
`TRIBBLE_STAGING_DB_PASSWORD` in its launch environment. It mounts these local
1Password-managed SSH key copies read-only:

- `~/Developer/tribble/tunnel-keys/vm-prod-pg-tunnel_key.pem`
- `~/Developer/tribble/tunnel-keys/vm-staging-pg-tunnel_key.pem`

Its endpoints are:

- MCP: `http://127.0.0.1:18080/mcp`
- Workbench: `http://127.0.0.1:18080/`
- Health: `http://127.0.0.1:18080/healthz`

Start it from a shell with the 1Password-backed variables loaded:

```sh
docker compose -f home/dbhub-tribble-compose.yaml up -d
```

Stopping this service removes no database data and leaves the host SSH-key
copies intact.

## Key principles

- **Everything is in `bootstrap/`.** Add Homebrew packages to `bootstrap/mise.toml`, CLIs to `bootstrap/tools.toml`, configs as `[dotfiles]` links and macOS preferences under `[bootstrap.settings.macos]`, then run `mise run apply`; don't `brew install` by hand.
- **1Password as SSH agent and secrets vault.** SSH keys live in 1Password; API keys are fetched with a 24 h local file cache.
- **Dual GitHub identities.** Conditional includes select the work identity by remote owner; SSH host aliases remain available for legacy remotes.
