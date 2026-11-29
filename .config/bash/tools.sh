# ==============================================================================
# tools.sh - Progressive Modern CLI Tooling (Auto-detect & Hook)
# ==============================================================================
# If installed, these modern tools are seamlessly enabled.
# If not installed, they are silently bypassed with zero errors or slowdowns.

# 1. fzf (Fuzzy Finder: Ctrl+R history, Ctrl+T files, Alt+C cd)
if command -v fzf >/dev/null 2>&1; then
    # Modern fzf integration
    if fzf --bash >/dev/null 2>&1; then
        eval "$(fzf --bash)"
    elif [[ -f /usr/share/fzf/shell/key-bindings.bash ]]; then
        # shellcheck source=/dev/null
        source /usr/share/fzf/shell/key-bindings.bash
    elif [[ -f "$HOME/.fzf.bash" ]]; then
        # shellcheck source=/dev/null
        source "$HOME/.fzf.bash"
    fi

    # Sensible fzf defaults (layout, border, colors)
    export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border --inline-info"
    if command -v fd >/dev/null 2>&1; then
        export FZF_DEFAULT_COMMAND="fd --type f --hidden --exclude .git"
        export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
        export FZF_ALT_C_COMMAND="fd --type d --hidden --exclude .git"
    elif command -v rg >/dev/null 2>&1; then
        export FZF_DEFAULT_COMMAND="rg --files --hidden --glob '!.git'"
        export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    fi
fi

# 2. zoxide (Smarter 'cd' command - `z <folder>`)
if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init bash)"
fi

# 3. direnv (Per-directory environment switcher)
if command -v direnv >/dev/null 2>&1; then
    eval "$(direnv hook bash)"
fi

# 4. starship prompt (Optional override if desired)
if [[ "${USE_STARSHIP:-0}" == "1" ]] && command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
fi
