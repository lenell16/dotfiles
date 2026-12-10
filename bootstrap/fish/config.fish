# ZoBookPro's fish config. mise bootstrap links this to
# ~/.config/fish/config.fish; functions live in functions/ beside it.

# --- Every shell -------------------------------------------------------------

set -gx EDITOR nvim
set -gx VISUAL nvim
set -gx LESS -R
set -gx FZF_DEFAULT_OPTS '--height 40% --layout=reverse --border'
# Homebrew's native libraries for builds such as node-canvas
set -gx PKG_CONFIG_PATH /opt/homebrew/lib/pkgconfig /opt/homebrew/share/pkgconfig

# In front of the system PATH, in this order. ~/.kiri/bin has Kiri's kiri and
# docker commands (`kiri setup` puts them there).
fish_add_path --global --move --path /opt/homebrew/bin /opt/homebrew/sbin ~/.kiri/bin ~/.npm-global/bin ~/.local/bin

# Ghostty terminal integration
if test -n "$GHOSTTY_SHELL_INTEGRATION_XDG_DIR"
    source $GHOSTTY_SHELL_INTEGRATION_XDG_DIR/fish/vendor_conf.d/ghostty-shell-integration.fish
end

# API keys from ~/.config/op/env.fish (written by `mise run apply` or
# refresh_api_keys)
test -f ~/.config/op/env.fish
and source ~/.config/op/env.fish

# Drop duplicate PATH entries (macOS path_helper, Cursor and others add the
# same directories again); the first one wins.
set -l _dedup
for _p in $PATH
    if test -n "$_p"; and not contains -- $_p $_dedup
        set -a _dedup $_p
    end
end
set -gx PATH $_dedup

# --- Login shells ------------------------------------------------------------

if status is-login; and test -x /opt/homebrew/bin/brew
    /opt/homebrew/bin/brew shellenv | source
end

# --- Interactive shells ------------------------------------------------------

status is-interactive; or return

set -g fish_greeting
set -g fish_color_command blue
set -g fish_color_param cyan
set -g fish_color_error red
set -g fish_color_normal normal

# mise first, so the tools below come from it
if test -x ~/.local/bin/mise
    ~/.local/bin/mise activate fish | source
end

# GitHub CLI: default lenell16; work account if any remote is tribble-ai or
# alonzotribble. gh-resync-account re-runs the check. After mise, which puts gh
# on PATH.
function __dotfiles_gh_autoswitch_apply
    set -l top $argv[1]
    if test -z "$top"
        gh auth switch --user lenell16 >/dev/null 2>&1
        return
    end
    for remote in (git -C $top remote 2>/dev/null)
        set -l url (git -C $top remote get-url $remote 2>/dev/null)
        test -z "$url"
        and continue
        if string match -qr 'github\.com[:/](alonzotribble|tribble-ai)/' $url
            gh auth switch --user alonzotribble >/dev/null 2>&1
            return
        end
    end
    gh auth switch --user lenell16 >/dev/null 2>&1
end

function __dotfiles_gh_autoswitch
    set -l top (git rev-parse --show-toplevel 2>/dev/null)
    if test "$top" = "$__dotfiles_gh_git_top"
        return
    end
    set -g __dotfiles_gh_git_top $top
    __dotfiles_gh_autoswitch_apply $top
end

function __dotfiles_gh_on_pwd --on-variable PWD
    __dotfiles_gh_autoswitch
end

command -q gh; and __dotfiles_gh_autoswitch

command -q starship; and test "$TERM" != dumb; and starship init fish | source
command -q zoxide; and zoxide init fish --cmd j | source
# fzf's key bindings: Ctrl-R history, Ctrl-T files, Alt-C cd
command -q fzf; and fzf --fish | source
command -q broot; and broot --print-shell-function fish | source # br

# Abbreviations
abbr --add -- ops 'op signin --raw'
abbr --add -- opc 'op account list'
abbr --add -- nf 'nix flake'
abbr --add -- nb 'nix build'
abbr --add -- nr 'nix run'
abbr --add -- ns 'nix shell'
abbr --add -- nd 'nix develop'
abbr --add -- nq 'nix-store --query'
abbr --add -- nse 'nix search nixpkgs'

# Navigation
alias .. 'cd ..'
alias ... 'cd ../..'
alias .... 'cd ../../..'
alias ..... 'cd ../../../..'
alias :q exit

# eza (lazy mise tool)
alias ls eza
alias ll 'eza -l'
alias la 'eza -la'
alias lla 'eza -la'
alias lt 'eza --tree'

# neovim
alias vi nvim
alias vim nvim

# Git
alias g git
alias gs 'git status'
alias ga 'git add'
alias gc 'git commit'
alias gp 'git push'
alias gl 'git pull'
alias gco 'git checkout'
alias gd 'git diff'
alias gb 'git branch'
alias glg 'git log --graph --oneline --decorate'

# Dotfiles
alias n '$EDITOR'
alias ncd 'cd ~/Work/github.com/lenell16/dotfiles'
alias config 'cd ~/Work/github.com/lenell16/dotfiles && $EDITOR'
alias nboot '$EDITOR ~/Work/github.com/lenell16/dotfiles/bootstrap/mise.toml'
alias ntools '$EDITOR ~/Work/github.com/lenell16/dotfiles/bootstrap/tools.toml'
alias nfish '$EDITOR ~/Work/github.com/lenell16/dotfiles/bootstrap/fish/config.fish'
alias npull 'pushd ~/Work/github.com/lenell16/dotfiles && git pull && popd'
alias mapply 'mise -C ~/Work/github.com/lenell16/dotfiles/bootstrap run apply'

# Nix (Determinate Nix, for nix shell / nix run; nothing system-wide)
alias ngc 'nix-collect-garbage -d'
alias ngco nix-collect-garbage
alias ngcl 'nix-store --gc'
alias nopt 'nix-store --optimize'
alias nqr 'nix why-depends'
alias nlk 'nix run nixpkgs#nix-tree'

# Airbyte tunnels
alias airbyte-prod-up 'ssh -fN airbyte-prod && portless alias airbyte-prod 8100 && portless alias airbyte-prod-proxy 8101'
alias airbyte-prod-down 'pkill -f \'ssh -fN airbyte-prod\' && portless alias --remove airbyte-prod && portless alias --remove airbyte-prod-proxy'
alias airbyte-test-up 'ssh -fN airbyte-test && portless alias airbyte-test 8200 && portless alias airbyte-test-proxy 8201'
alias airbyte-test-down 'pkill -f \'ssh -fN airbyte-test\' && portless alias --remove airbyte-test && portless alias --remove airbyte-test-proxy'
alias airbyte-staging-up 'ssh -fN airbyte-staging && portless alias airbyte-staging 8300 && portless alias airbyte-staging-proxy 8301'
alias airbyte-staging-down 'pkill -f \'ssh -fN airbyte-staging\' && portless alias --remove airbyte-staging && portless alias --remove airbyte-staging-proxy'
