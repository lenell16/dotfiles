function load_api_keys
    if test -f "$HOME/.config/op/env.fish"
        source "$HOME/.config/op/env.fish"
    end
end
