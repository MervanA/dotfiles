# ==============================================================================
# aliases.sh - Custom Command Shortcuts (Original Muscle-Memory & Safe Defaults)
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. Core Utilities (Safe & Verbose)
# ------------------------------------------------------------------------------
alias cp='cp -riv'
alias mv='mv -iv'
alias rm='rm -riv'
alias mkdir='mkdir -vp'

# ------------------------------------------------------------------------------
# 2. Navigation & Display
# ------------------------------------------------------------------------------
alias cls='printf "\e[H\e[2J"'
alias vi='vim'
if command -v tree >/dev/null 2>&1; then
    alias dt='tree -ch'
else
    alias dt='ls -lha'
fi
alias du='du -ch'
alias df='df -h'
alias ping='ping -c 4'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias -- -='cd -'

# ------------------------------------------------------------------------------
# 3. Colored Outputs (Feature-detected for RHEL 7+ / older coreutils safety)
# ------------------------------------------------------------------------------
if command -v ip >/dev/null 2>&1 && ip -color=auto -V >/dev/null 2>&1; then
    alias ip='ip -color=auto'
fi
alias grep='grep --color=auto'
if command -v diff >/dev/null 2>&1 && diff --color=auto /dev/null /dev/null >/dev/null 2>&1; then
    alias diff='diff --color=auto'
fi
if command -v dir >/dev/null 2>&1; then
    alias dir='dir --color=auto'
fi
if command -v vdir >/dev/null 2>&1; then
    alias vdir='vdir --color=auto'
fi

# ------------------------------------------------------------------------------
# 4. Directory Listing (als as base for ls)
# ------------------------------------------------------------------------------
alias als='ls --color=auto --classify --show-control-chars --time-style="long-iso"'
alias ls='ls --color=auto'
alias ll='ls -lha'
alias la='ls -A'
alias lX='als -lXhAF'   # Sort by file extension alphabetically
alias lS='als -lSrhAF'  # Reverse sort by file size (largest at bottom)
alias lR='als -lRhAF'   # Recursive subdirectory list
alias lt='als -ltrhAF'  # Reverse sort by modified time (newest at bottom)
alias lD='als -ld */'   # List directories only

# Progressive enhancement for optional modern tools (if installed)
if command -v eza >/dev/null 2>&1; then
    alias ez='eza --group-directories-first --icons=auto'
fi
if command -v bat >/dev/null 2>&1; then
    alias ccat='command cat'
    alias bat='bat --paging=never --style=plain'
fi
if command -v rg >/dev/null 2>&1; then
    alias rgi='rg -i'
fi

# ------------------------------------------------------------------------------
# 5. Fast Permissions
# ------------------------------------------------------------------------------
alias 600='chmod -v 600'
alias 644='chmod -v 644'
alias 700='chmod -v 700'
alias 711='chmod -v 711'
alias 755='chmod -v 755'
alias 777='chmod -v 777'

# ------------------------------------------------------------------------------
# 6. Miscellaneous & Archives
# ------------------------------------------------------------------------------
alias hi='history | grep -i'
unalias ps 2>/dev/null || true
ps() {
    if [[ $# -eq 0 ]]; then
        command ps faxu 2>/dev/null || command ps aux
    else
        command ps "$@"
    fi
}
alias wget='wget -c'
alias mktar='tar -cvf'
alias mkxz='tar -cvJf'
alias mkgz='tar -cvzf'
alias path='echo -e "${PATH//:/\\n}"'

# Tmux quick session helpers (Zero external tools)
if command -v tmux >/dev/null 2>&1; then
    alias t='tmux attach 2>/dev/null || tmux new-session'
    alias ts='tmux list-sessions 2>/dev/null || echo "No active tmux sessions."'
    alias tn='tmux new-session -s'
fi

# ------------------------------------------------------------------------------
# 7. Git Shortcuts
# ------------------------------------------------------------------------------
if command -v git >/dev/null 2>&1; then
    alias g='git'
    alias gs='git status -sb'
    alias ga='git add'
    alias gaa='git add -A'
    alias gc='git commit -v'
    alias gcm='git commit -m'
    alias gco='git checkout'
    alias gcb='git checkout -b'
    alias gd='git diff'
    alias gds='git diff --staged'
    alias gp='git push'
    alias gpl='git pull --rebase'
    alias gl='git log --graph --pretty=format:"%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset" --abbrev-commit -n 20'
fi
