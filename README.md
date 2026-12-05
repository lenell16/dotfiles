# dotfiles

Declarative macOS system configuration for `ZoBookPro` (Apple Silicon).

## Stack

- **nix-darwin** + **home-manager** — primary config layer
- **Homebrew** — secondary layer for GUI apps and packages with Hydra cache issues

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
darwin/brew.nix      # Homebrew taps, brews, casks
darwin/system-defaults.nix  # macOS preference knobs
home/home.nix        # user environment: programs, shell, git, SSH
home/packages.nix    # home.packages list
home/aliases.nix     # fish aliases, abbreviations, quick-edit shortcuts
scripts/             # one-off scripts (e.g. 1Password URL sync)
```

## Mise migration list

This records the intended ownership for future migrations. The current package
declarations are in [`home/packages.nix`](home/packages.nix) and
[`darwin/brew.nix`](darwin/brew.nix).

| Intended scope | Tools | Migration notes |
| --- | --- | --- |
| Global Mise defaults | Node.js 24, `pnpm`, `fd`, `ripgrep`, `yt-dlp` | Node and pnpm are convenience defaults. Repos can pin their own versions. Check Node's PATH precedence with Vite+ and `yt-dlp`'s FFmpeg dependency when moving them. |
| Project dependencies | `turbo`, `grpc-tools`, `node-pre-gyp` | Declare in the project's `package.json` where directly needed. Check package scripts and native addon builds before dropping the global copies. |
| Project Mise tools | Infisical, Azure Functions Core Tools (`func`), Azure CLI (`az`) | Declare in the repos that call them. DS9's `positronic-files` runs `func start`, and its Presenton scripts use `az`. Carry over `application-insights` or `azure-devops` where the workflow uses them. |
| Omit from the default setup | Supabase CLI, Atlassian CLI (`acli`) | Remove their Brew formulas and unused tap/trust entries once any callers have a project-local install. Knowhere already calls `supabase` from a package script. Add `acli` to a project when a workflow calls for it. |
| Remove candidate | JDK 21 | Commit `f3eb7d3` added it for general Java development. A search of local project manifests and scripts found no JDK consumer. The shell's `java` is Nix's Zulu 21, `JAVA_HOME` is unset, and macOS `java_home` finds no registered JDK. DataGrip ships its own runtime. Add `java` to a project's Mise config if a build needs it. |
| Undecided | `uv` | Revisit separately. The current shell resolves the standalone copy in `~/.local/bin`. |

On ZoBookPro, nix-darwin owns macOS settings and the Brew inventory, and Home
Manager already activates Mise in fish. A tracked fragment under
`~/.config/mise/conf.d/` can hold the portable CLI defaults. A project's
`mise.toml` can override those versions, and its `package.json` can declare npm
dependencies.

On fresh fleet Macs, [Fleet Bootstrap](https://github.com/lenell16/fleet/blob/HEAD/docs/bootstrap.md)
provisions host packages and apps and deploys global Mise tool fragments. Its
macOS fragment already includes Node, `fd`, `ripgrep`, and `yt-dlp`. Bootstrap
guards against running on ZoBookPro because its `brew:` packages would share the
prefix that nix-darwin cleans during `drs`.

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

- **Homebrew is declarative.** `cleanup = "zap"` removes anything undeclared.
- **1Password as SSH agent and secrets vault.** SSH keys live in 1Password; API keys are fetched with a 24 h local file cache.
- **Dual GitHub identities.** Conditional includes select the work identity by remote owner; SSH host aliases remain available for legacy remotes.
