# dotfiles

Declarative macOS configuration for `ZoBookPro` (Apple Silicon), applied with
[mise bootstrap](https://mise.jdx.dev) from [`bootstrap/`](bootstrap/).

It covers Homebrew formulas and casks, fonts, CLIs, the fish, git, SSH and
starship configs, 1Password-backed API keys, macOS preferences, the firewall,
Touch ID sudo, hostname, DNS and the login shell. Determinate Nix is still
installed for `nix shell` and `nix run`, but manages nothing; nix-darwin and
Home Manager were removed in December 2026 (the flake is in git history).

## Use

Needs mise 2026.11.16 or newer.

| Command | What it does |
|---------|-------------|
| `mapply` | Apply everything (`mise run apply` in `bootstrap/`) |
| `mise run apply --dry-run` | Preview, from `bootstrap/` |
| `mise run upgrade` | Upgrade the Homebrew packages, from `bootstrap/` |
| `refresh_api_keys` | Re-read the API keys from 1Password into the current fish shell |
| `ngc` | Nix garbage collect + delete old generations |

If a third-party tap cask fails with a GitHub 403, rerun with
`GITHUB_TOKEN=$(gh auth token)` (mise hit the anonymous API rate limit).

## Layout

```
bootstrap/mise.toml        # the machine: packages, hooks, [dotfiles] links, login shell, sudo_local, firewall, macOS preferences
bootstrap/tools.toml       # global Mise CLIs
bootstrap/projects/        # Mise configs linked into project folders (Tribble)
bootstrap/fish/            # config.fish and functions/
bootstrap/git/             # personal and work identities, global ignore
bootstrap/ssh/             # SSH hosts (~/.ssh/config.d/personal)
bootstrap/starship.toml    # prompt
bootstrap/op/env.fish.tpl  # 1Password references for API keys
bootstrap/scripts/         # hooks: Workman layout, OpenMono fonts, git/SSH includes, API keys, hostname and DNS
scripts/                   # one-off helpers
```

## Principles

- **Everything is in `bootstrap/`.** Add Homebrew packages to `bootstrap/mise.toml`, CLIs to `bootstrap/tools.toml`, configs as `[dotfiles]` links and macOS preferences under `[bootstrap.settings.macos]`, then run `mise run apply`. Don't `brew install` by hand.
- **Configs are symlinks.** Editing a file under `bootstrap/` changes the live config. Files other tools write to (`~/.config/git/config`, `~/.ssh/config`) stay plain files that include the managed parts.
- **1Password holds the secrets.** API keys are resolved into `~/.config/op/env.fish` when you apply or run `refresh_api_keys`, so new shells don't call 1Password.
- **Two GitHub identities.** Git and `gh` switch to the work account for `tribble-ai` and `alonzotribble` remotes.

See [AGENTS.md](AGENTS.md) for the details coding agents need.
