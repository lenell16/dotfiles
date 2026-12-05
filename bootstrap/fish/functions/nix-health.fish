function nix-health --description="Run Nix flake health checks"
    echo 'Running Nix health checks...'
    nix flake check ~/Work/github.com/lenell16/dotfiles
    echo 'All checks passed!'
end
