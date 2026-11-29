# ==============================================================================
# env.sh - Environment Variables & XDG Standard Paths
# ==============================================================================

# XDG Base Directory Specification
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"

# Ensure standard user directories exist
mkdir -p "$XDG_CONFIG_HOME" "$XDG_DATA_HOME" "$XDG_STATE_HOME" "$XDG_CACHE_HOME" "$HOME/.local/bin" 2>/dev/null

# Clean & Deduplicated PATH assembly
_prepend_path() {
    local dir="$1"
    if [[ -d "$dir" ]]; then
        # Remove any existing occurrence so $dir is guaranteed to take top precedence
        PATH=":${PATH}:"
        PATH="${PATH//:${dir}:/:}"
        PATH="${PATH#:}"
        PATH="${PATH%:}"
        PATH="${dir}${PATH:+:${PATH}}"
    fi
}
_append_path() {
    local dir="$1"
    if [[ -d "$dir" ]] && [[ ":$PATH:" != *":$dir:"* ]]; then
        PATH="$PATH:$dir"
    fi
}

# Language & Domain Tools (only added if installed on this host)
export GOPATH="${GOPATH:-$HOME/go}"
_append_path "/usr/local/go/bin"
_append_path "$GOPATH/bin"
_append_path "$HOME/.eric/moshell"

# User-specific bin directories take highest precedence
_prepend_path "$HOME/bin"
_prepend_path "$HOME/.local/bin"

export PATH
unset -f _prepend_path _append_path

# Default Programs
export VISUAL="vim"
export EDITOR="vim"
export PAGER="less"

# Pager & Less settings (Auto-detect less >= 581 for --use-color; fallback to TERMCAP on older servers)
export MANROFFOPT="-c"
export LESSCHARSET="utf-8"
if command -v less >/dev/null 2>&1 && less -V 2>/dev/null | awk 'NR==1 {exit ($2+0 >= 581 ? 0 : 1)}'; then
    export LESS='-R --use-color -DEkR$DPwK$DSkW$Dd+Y$Dkw$DsYW$Du+G'
else
    export LESS='-R'
    export LESS_TERMCAP_mb=$'\e[1;31m'     # begin blink
    export LESS_TERMCAP_md=$'\e[1;33m'     # begin bold (headings)
    export LESS_TERMCAP_me=$'\e[0m'        # reset bold/blink
    export LESS_TERMCAP_so=$'\e[1;33;40m'  # begin standout (search/status)
    export LESS_TERMCAP_se=$'\e[0m'        # reset standout
    export LESS_TERMCAP_us=$'\e[1;32m'     # begin underline (flags/vars)
    export LESS_TERMCAP_ue=$'\e[0m'        # reset underline
fi

# Terminal & Colors
export CLICOLOR=1
if [[ "$TERM" != *"256color"* && "$TERM" != "screen"* && "$TERM" != "xterm"* ]]; then
    export TERM="xterm-256color"
fi

# Locale settings (UTF-8 priority)
if [[ -z "${LANG:-}" ]]; then
    export LANG="en_US.UTF-8"
    export LC_ALL="en_US.UTF-8"
fi

# Shell History Settings (Preserved from original exports)
export HISTSIZE='100000'
export HISTFILESIZE='100000'
export HISTFILE="$XDG_STATE_HOME/bash/history"
mkdir -p "$XDG_STATE_HOME/bash" 2>/dev/null
export HISTCONTROL='ignoreboth:erasedups'
export HISTTIMEFORMAT='%F %T '
export HISTIGNORE='=ls *:rm *:sudo ls *:bg:fg:history*:exit:clear:cd:..'
