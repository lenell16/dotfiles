function refresh_api_keys --description 'Re-resolve API keys from 1Password and load them'
    # This file is a symlink into the repo; inject-op-env.sh sits beside fish/.
    set -l script (path resolve (status current-filename) | path dirname)/../../scripts/inject-op-env.sh
    bash $script
    or return
    source ~/.config/op/env.fish
end
