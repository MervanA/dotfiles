# ==============================================================================
# keybindings.sh - Vi Editing Mode with Emacs Conveniences & Custom Readline
# ==============================================================================

# Assets directory for custom dircolors and inputrc
_BASH_ASSETS="${XDG_CONFIG_HOME:-$HOME/.config}/bash/assets"

# Custom dircolors (force Bourne syntax and guarantee no blue-on-green ow/tw blocks)
if [[ -f "$_BASH_ASSETS/dircolors" ]] && command -v dircolors >/dev/null 2>&1; then
    eval "$(dircolors -b "$_BASH_ASSETS/dircolors" 2>/dev/null)" || true
fi
# Always override default RHEL/GNU blue-on-green (34;42) for world-writable/sticky dirs
export LS_COLORS="${LS_COLORS:+${LS_COLORS}:}di=01;36:ow=01;33;04:tw=01;36;04:st=01;36"

# Load custom inputrc file
if [[ -f "$_BASH_ASSETS/inputrc" ]]; then
    bind -f "$_BASH_ASSETS/inputrc" 2>/dev/null
fi

# Enable Vi editing mode
set -o vi
bind 'set editing-mode vi' 2>/dev/null

# Show mode in prompt if supported by readline
bind 'set show-mode-in-prompt on' 2>/dev/null
# Insert mode cursor: steady vertical bar (beam)
bind 'set vi-ins-mode-string \1\e[6 q\2' 2>/dev/null
# Normal/Command mode cursor: steady block
bind 'set vi-cmd-mode-string \1\e[2 q\2' 2>/dev/null

# Space expansions
bind '" ": magic-space' 2>/dev/null
bind '"\C- ": shell-expand-line' 2>/dev/null

# History search with prefix matching on Up/Down arrows in both modes
bind -m vi-insert '"\e[A": history-search-backward' 2>/dev/null
bind -m vi-insert '"\e[B": history-search-forward' 2>/dev/null
bind -m vi-command '"\e[A": history-search-backward' 2>/dev/null
bind -m vi-command '"\e[B": history-search-forward' 2>/dev/null

# Emacs shortcuts inside Vi Insert Mode for fast line navigation
bind -m vi-insert '"\C-a": beginning-of-line' 2>/dev/null
bind -m vi-insert '"\C-e": end-of-line' 2>/dev/null
bind -m vi-insert '"\C-u": unix-line-discard' 2>/dev/null
bind -m vi-insert '"\C-k": kill-line' 2>/dev/null
bind -m vi-insert '"\C-w": unix-word-rubout' 2>/dev/null
bind -m vi-insert '"\C-d": delete-char' 2>/dev/null
bind -m vi-insert '"\C-h": backward-delete-char' 2>/dev/null
bind -m vi-insert '"\C-l": clear-screen' 2>/dev/null
bind -m vi-insert '"\C-r": reverse-search-history' 2>/dev/null
bind -m vi-insert '"\C-p": previous-history' 2>/dev/null
bind -m vi-insert '"\C-n": next-history' 2>/dev/null

# Quick edit command in $EDITOR (in command mode: 'v')
bind -m vi-command '"v": edit-and-execute-command' 2>/dev/null

# Instant Ctrl-Z toggle: background Vim with Ctrl-Z, return to Vim from shell with Ctrl-Z!
_ctrl_z_toggle() {
    if [[ -z "$READLINE_LINE" ]]; then
        fg 2>/dev/null || true
    else
        kill -TSTP $$ 2>/dev/null || true
    fi
}
bind -x '"\C-z": _ctrl_z_toggle' 2>/dev/null
