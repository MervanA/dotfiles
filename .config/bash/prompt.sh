# ==============================================================================
# prompt.sh - Signature Classic 2-Line Prompt (Harmonized with Tmux Colors)
# ==============================================================================

# Fast, robust IP resolver (cached once per shell session; pass --refresh to re-query)
_get_ip_address() {
    if [[ "${1:-}" != "--refresh" && -n "${_PROMPT_CACHED_IP:-}" ]]; then
        printf '%s\n' "$_PROMPT_CACHED_IP"
        return 0
    fi
    local ip=""
    if command -v hostname >/dev/null 2>&1; then
        ip=$(hostname -I 2>/dev/null | awk '{if (NF>1) {print $2} else {print $1}}')
    fi
    if [[ -z "$ip" ]] && command -v ip >/dev/null 2>&1; then
        ip=$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src") print $(i+1)}')
        if [[ -z "$ip" ]]; then
            ip=$(ip -4 addr show scope global 2>/dev/null | awk '/inet/ {print $2}' | cut -d/ -f1 | head -n 1)
        fi
    fi
    _PROMPT_CACHED_IP="${ip:-N/A}"
    printf '%s\n' "$_PROMPT_CACHED_IP"
}

# Lightweight, NFS-safe git branch indicator
_get_git_branch() {
    command -v git >/dev/null 2>&1 || return
    local branch
    branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null) || return
    local dirty=""
    if [[ "${DOTFILES_GIT_NO_DIRTY:-0}" != "1" ]] && [[ "$(git config --bool bash.hideDirty 2>/dev/null)" != "true" ]]; then
        # Fast tracked-file diff avoids crawling untracked trees on large/NFS repos
        if ! git diff --no-ext-diff --quiet 2>/dev/null || ! git diff --cached --no-ext-diff --quiet 2>/dev/null; then
            dirty="*"
        fi
    fi
    printf ' \[\033[35m\](%s%s)\[\033[0m\]' "$branch" "$dirty"
}

# Cache IP once at shell startup (avoids subshell fork on every Enter)
_get_ip_address >/dev/null

_build_prompt() {
    # Exact ANSI codes matching Tmux's color palette:
    # yellow  -> \033[33m       (Tmux fg=yellow)
    # green   -> \033[32m       (Tmux fg=green)
    # gray    -> \033[38;5;244m (Tmux fg=colour244)
    # red     -> \033[31m       (Tmux fg=red)
    # blue    -> \033[34m       (Tmux fg=blue)
    # reset   -> \033[0m        (Tmux fg=default)
    local c_reset="\[\033[0m\]"
    local c_yellow="\[\033[33m\]"
    local c_green="\[\033[32m\]"
    local c_gray="\[\033[38;5;244m\]"
    local c_red="\[\033[31m\]"
    local c_blue="\[\033[34m\]"
    local c_inverted="\[\033[7m\]"

    local ipAddress="${_PROMPT_CACHED_IP:-N/A}"

    local server_prefix=""
    if [[ -n "${UI_PRES_SERVER:-}" ]]; then
        server_prefix="${c_inverted}${c_red}${UI_PRES_SERVER%%.*}${c_reset} "
    fi

    local git_info
    git_info="$(_get_git_branch)"

    # Original classic layout:
    # ┌[\w (branch*) | IP | \u]
    # └[$ 
    PS1="${c_yellow}┌[${c_reset}"
    PS1+="${c_green}\w${c_reset}${git_info}"
    PS1+="${c_gray} | ${c_reset}"
    PS1+="${server_prefix}${c_red}${ipAddress}${c_reset}"
    PS1+="${c_gray} | ${c_reset}"
    PS1+="${c_blue}\u${c_reset}"
    PS1+="${c_yellow}]${c_reset}\n"
    PS1+="${c_yellow}└[${c_reset}"
    PS1+="${c_gray}\\$ ${c_reset}"
}

PROMPT_COMMAND="_build_prompt"
