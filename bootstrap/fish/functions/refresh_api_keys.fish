function refresh_api_keys
    set -l tpl "$HOME/.config/op/env.fish.tpl"
    set -l out "$HOME/.config/op/env.fish"
    set -l op_bin
    for candidate in /opt/homebrew/bin/op /usr/local/bin/op
        if test -x $candidate
            set op_bin $candidate
            break
        end
    end
    if test -z "$op_bin"
        echo "refresh_api_keys: op not found (install 1password-cli)" >&2
        return 1
    end
    if not test -f $tpl
        echo "refresh_api_keys: missing $tpl" >&2
        return 1
    end
    set -l tmp (mktemp -t op_env_fish.XXXXXX)
    if not $op_bin inject --in-file $tpl --out-file $tmp 2>/dev/null
        rm -f $tmp
        echo "refresh_api_keys: op inject failed (unlock 1Password?)" >&2
        return 1
    end
    chmod 600 $tmp
    mv -f $tmp $out
    source $out
end
