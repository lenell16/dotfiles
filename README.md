# dotfiles

Declarative macOS system configuration for `ZoBookPro` (Apple Silicon).

## Stack

- **nix-darwin** + **home-manager** — primary config layer
- **mise bootstrap** — Homebrew formulas and casks ([`bootstrap/mise.toml`](bootstrap/mise.toml)); taking over from Nix piece by piece

## Quick start

| Alias | Command |
|-------|---------|
| `drs` | `sudo darwin-rebuild switch --flake ~/Work/github.com/lenell16/dotfiles` |
| `nup` | `nix flake update` |
| `nck` | `nix flake check` |
| `nopt` | Optimize the Nix store |
| `ngc` | Garbage collect + delete old generations |

Format Nix files with `nix fmt` (uses `nixfmt-rfc-style`).

## Repo structure

```
flake.nix            # root flake: inputs, darwinConfigurations
darwin/darwin.nix    # system-level config: hostname, DNS, shells, launchd agents
darwin/brew.nix      # turns nix-darwin's Homebrew module off (packages are in bootstrap/)
bootstrap/mise.toml  # mise bootstrap: Homebrew formulas and casks; `mise run apply`
darwin/system-defaults.nix  # macOS preference knobs
home/home.nix        # user environment: programs, shell, git, SSH
home/packages.nix    # home.packages list
home/aliases.nix     # fish aliases, abbreviations, quick-edit shortcuts
scripts/             # one-off scripts (e.g. 1Password URL sync)
```

## Mise migration list

ZoBookPro is moving off Nix onto a Mise setup in [`bootstrap/`](bootstrap/), one
piece at a time: Homebrew packages first, then CLIs, then configs, then system
settings. Once Nix manages nothing, that setup becomes the basis for a fleet
personal-Mac definition.

Homebrew is done: every formula and cask is declared in
[`bootstrap/mise.toml`](bootstrap/mise.toml), and nix-darwin no longer runs
`brew bundle`.

CLIs are done too, except the ones Home Manager configures:

| Now in | Tools | Notes |
| --- | --- | --- |
| [`bootstrap/tools.toml`](bootstrap/tools.toml), linked to `~/.config/mise/conf.d/personal.toml` | Node.js 24, `pnpm`, `fd`, `ripgrep`, `jq`, `lazygit`, `yt-dlp`, `ffmpeg`, `deno` | Global defaults; a repo's own `mise.toml` overrides them. Vite+'s `node` stays first on PATH. `yt-dlp` needs `ffmpeg` to merge formats and `deno` for YouTube's JS challenges (Nix's `yt-dlp` bundled both). Home Manager keeps the `lg` wrapper for lazygit. |
| [`bootstrap/projects/tribble-ai.toml`](bootstrap/projects/tribble-ai.toml), linked to `~/Developer/repos/github.com/tribble-ai/mise.toml` | Azure CLI (`az`), Azure Functions Core Tools (`func`), Infisical | Applies to every clone under that folder without adding a file to the team's repos. DS9 uses none of the `application-insights` or `azure-devops` extensions, so they're dropped. |
| Homebrew ([`bootstrap/mise.toml`](bootstrap/mise.toml)) | cairo, pango, pixman, libpng, glib, fontconfig, giflib, pkgconf | Native libraries for node-canvas. `PKG_CONFIG_PATH` points at `/opt/homebrew`. |
| Project `package.json` | `turbo`, `grpc-tools`, `node-pre-gyp` | DS9 already declares `turbo` and `grpc-tools`; native addons bring `node-pre-gyp`. |
| Project `mise.toml` | Supabase CLI | Knowhere pins it. |
| Removed | JDK 21, Atlassian CLI (`acli`), Nix's `curl` | No project used JDK 21 (commit `f3eb7d3` added it for general Java development); add `java` to a project's Mise config if a build needs it. `curl` is macOS's own now. |
| Unchanged | `uv` | The standalone copy in `~/.local/bin`, outside both Nix and Mise. |
| Still Nix | starship, zoxide, fzf, eza, yazi, neovim, gh, broot, difftastic, direnv; `any-nix-shell`, `nixd`, `nixfmt`, `nixpkgs-fmt` | Home Manager writes the first group's fish setup and config, so they move with the configs (step 4). The Nix tooling goes when Nix does. |

On ZoBookPro, nix-darwin still owns macOS settings, and Home Manager activates
Mise in fish.

On fresh fleet Macs, [Fleet Bootstrap](https://github.com/lenell16/fleet/blob/HEAD/docs/bootstrap.md)
provisions host packages and apps and deploys global Mise tool fragments. Its
macOS fragment already includes Node, `fd`, `ripgrep`, and `yt-dlp`. Its macOS
layer refuses to run on a nix-darwin host, so ZoBookPro uses its own setup in
`bootstrap/` until Nix is gone.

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

- **Homebrew is declared in `bootstrap/mise.toml`.** Add packages there and run `mise run apply`; don't `brew install` by hand.
- **1Password as SSH agent and secrets vault.** SSH keys live in 1Password; API keys are fetched with a 24 h local file cache.
- **Dual GitHub identities.** Conditional includes select the work identity by remote owner; SSH host aliases remain available for legacy remotes.
