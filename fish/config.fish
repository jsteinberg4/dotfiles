# Equivalent to a bashrc file
# file:///opt/homebrew/Cellar/fish/3.7.1/share/doc/fish/language.html#configuration-files

# Helpful for homebrew setup: https://gist.github.com/gagarine/cf3f65f9be6aa0e105b184376f765262
if status is-interactive
    # Vim keybind
    # Set this early so other application keybindings don't get overwritten (e.g. fzf)
    fish_vi_key_bindings

    # NOTE: This block causes config.fish to reload twice. Keep after vi bindings but before all else.
    # Reload caused by atuin ptp_proxy (need for output capture)
    if type -q atuin
        set -gx ATUIN_HOME $HOME/.config/atuin
        # echo "atuin: $ATUIN_HOME"
        atuin init fish | source
    end

    # Set this to empty string to suppress
    # set -g fish_greeting ""
    function fish_greeting
        fortune -s | cowsay -r
    end

    # Commands to run in interactive sessions can go here
    function _warn -a msg
        begin
            set_color --bold yellow
            echo "[WARNING] $msg"
            set_color normal
        end >&2
    end

    # Example from file:///opt/homebrew/Cellar/fish/3.7.1/share/doc/fish/interactive.html#abbreviations
    function multicd
        echo cd (string repeat -n (math (string length -- $argv[1]) - 1) ../)
    end
    abbr --add dotdot --regex '^\.\.+$' --function multicd

    if type -q lazygit
        abbr --add lg lazygit
    end
    # Use uv instead of raw pip
    if type -q uv
        abbr --add pip uv pip
    end

    # Use bat instead of cat if present
    if type -q bat
        # `--wraps` tells fish to use the completion options from bat
        function cat --wraps=bat
            _warn "Use bat instead of cat"
            command bat $argv
        end
    end

    # Use eza instead of ls
    if type -q eza
        set -l eza_universal_args --icons=always --git
        abbr --add eza eza $eza_universal_args

        function ls --wraps=eza
            _warn "Use `eza` instead of `ls`" >&2
            command eza $eza_universal_args $argv
        end

        function ll --wraps=eza
            set -l common_args -A --long --header
            set -l lines (command eza -A --oneline $argv 2>/dev/null | wc -l | string trim)

            if test "$lines" -ge 30
                command eza $eza_universal_args $common_args --grid $argv
            else
                command eza $eza_universal_args $common_args $argv
            end
        end

        function tree --wraps=eza
            command eza $eza_universal_args -T --long --header $argv
        end
    end

    # fzf setup
    if type -q fzf
        # General explanation:
        # https://junegunn.github.io/fzf/shell-integration/#key-bindings
        #
        if type -q atuin
            # Disable CTRL-R history search, use atuin
            # https://junegunn.github.io/fzf/shell-integration/#setting-up-shell-integration
            fzf --fish | FZF_CTRL_R_COMMAND= source
        else
            fzf --fish | source
        end

        set -gx FZF_DEFAULT_OPTS '--tmux 80%,60%'

        if type -q rg
            function rgf --wraps=fzf
                set -l reload 'reload:rg --column --color=always --smart-case {q} || :'
                set -l opener "if test $FZF_SELECT_COUNT -eq 0
                nvim {1} +{2} # No selection. Open current line in vim
            else
                nvim +cw -q {+f} # Build quickfix list for selected items
            end"

                command fzf --disabled --ansi --multi \
                    --bind "start:$reload" --bind "change:$reload" \
                    --bind "enter:become:$opener" \
                    --bind "ctrl-o:execute:$opener" \
                    --bind 'alt-a:select-all,alt-d:deselect-all,ctrl-/:toggle-preview' \
                    --delimiter : \
                    --preview 'bat --style=full --color=always --highlight-line {2} {1}' \
                    --preview-window '~4,+{2}+4/3,<80(up)' \
                    --query "$argv"
            end
        end
    end

    if type -q zoxide
        zoxide init fish | source
    end

    # Load custom work env, tools, etc only if present
    # status dynamically finds dir containing config.fish
    set -l work_config (status dirname)/work.fish
    if test -f $work_config
        source $work_config
    end

end
