function sysinfo
    echo "System Information"
    echo "=================="
    echo "OS: $(uname -srm)"
    echo "Host: $(hostname)"
    echo "Uptime: $(uptime | sed 's/.*up \\([^,]*\\), .*/\\1/')"
    echo "Shell: $SHELL"
    echo "Terminal: $TERM"
    echo "Nix Version: $(nix --version)"
end
