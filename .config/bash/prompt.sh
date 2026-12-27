# ==============================================================================
# prompt.sh - Signature 2-Line Prompt (Harmonized with Tmux Colors)
# ==============================================================================

# Defer to Starship if explicitly enabled in tools.sh
if [[ "${USE_STARSHIP:-0}" == "1" ]] && command -v starship >/dev/null 2>&1; then
    return 0
fi

# Native Bash 4+ path truncation (~/.../a/b/c) with zero subshells
PROMPT_DIRTRIM="${PROMPT_DIRTRIM:-3}"

# Disable default Python venv / Conda PS1 prefixing so we render it cleanly inside ┌[...]
export VIRTUAL_ENV_DISABLE_PROMPT=1
export CONDA_CHANGEPS1=false

# Fast, robust IPv4 resolver (cached once per shell session; pass --refresh to re-query)
# Set DOTFILES_PROMPT_IP in ~/.bashrc.local to override statically.
_get_ip_address() {
    if [[ -n "${DOTFILES_PROMPT_IP:-}" ]]; then
        _PROMPT_CACHED_IP="$DOTFILES_PROMPT_IP"
        printf '%s\n' "$_PROMPT_CACHED_IP"
        return 0
    fi
    if [[ "${1:-}" != "--refresh" && -n "${_PROMPT_CACHED_IP:-}" ]]; then
        printf '%s\n' "$_PROMPT_CACHED_IP"
        return 0
    fi

    local ip=""
    # 1. Prefer primary outbound IPv4 from kernel routing table (local lookup, no packets sent)
    if command -v ip >/dev/null 2>&1; then
        ip=$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src") {print $(i+1); exit}}')
    fi

    # 2. Fallback to hostname -I (IPv4 only, skipping loopback/link-local and preferring non-docker)
    if [[ -z "$ip" ]] && command -v hostname >/dev/null 2>&1; then
        ip=$(hostname -I 2>/dev/null | awk '
            {
                fallback = ""
                for (i = 1; i <= NF; i++) {
                    if ($i ~ /:/) continue                     # skip IPv6
                    if ($i ~ /^127\./ || $i ~ /^169\.254\./) continue
                    if ($i ~ /^172\.(1[7-9]|2[0-9]|3[0-1])\./) {
                        if (fallback == "") fallback = $i
                        continue
                    }
                    print $i; exit
                }
                if (fallback != "") print fallback
            }')
    fi

    # 3. Final fallback to ip -4 addr show scope global
    if [[ -z "$ip" ]] && command -v ip >/dev/null 2>&1; then
        ip=$(ip -4 addr show scope global 2>/dev/null | awk '
            /inet / {
                split($2, a, "/")
                addr = a[1]
                if (addr ~ /^127\./ || addr ~ /^169\.254\./) next
                if ($NF ~ /^(docker|br-|veth)/) {
                    if (fallback == "") fallback = addr
                    next
                }
                print addr; exit
            }
            END { if (fallback != "") print fallback }')
    fi

    _PROMPT_CACHED_IP="${ip:-N/A}"
    printf '%s\n' "$_PROMPT_CACHED_IP"
}

# User-friendly helper to refresh cached IP (e.g., after VPN connect/disconnect)
prompt-refresh-ip() {
    _get_ip_address --refresh
}

# Enhanced, NFS- & legacy-Git-safe git status indicator
# Shows: branch (or @short-sha if detached), staged (+), unstaged (*), untracked (?), ahead/behind (↑n↓m)
# Set DOTFILES_GIT_NO_DIRTY=1 or `git config --bool bash.hideDirty true` for fast branch-only mode.
_get_git_info() {
    command -v git >/dev/null 2>&1 || return

    local branch=""
    if [[ "${DOTFILES_GIT_NO_DIRTY:-0}" == "1" ]] || [[ "$(GIT_OPTIONAL_LOCKS=0 git config --bool bash.hideDirty 2>/dev/null)" == "true" ]]; then
        branch=$(GIT_OPTIONAL_LOCKS=0 git rev-parse --abbrev-ref HEAD 2>/dev/null) || return
        if [[ "$branch" == "HEAD" ]]; then
            branch="@$(GIT_OPTIONAL_LOCKS=0 git rev-parse --short HEAD 2>/dev/null)"
        fi
        printf ' \[\033[35m\](%s)\[\033[0m\]' "$branch"
        return
    fi

    local status_out
    status_out=$(GIT_OPTIONAL_LOCKS=0 git status --porcelain=v1 -b 2>/dev/null) || return
    [[ -z "$status_out" ]] && return

    local header="" staged="" unstaged="" untracked="" ahead="" behind=""
    local line first_line=1
    while IFS= read -r line; do
        if (( first_line )); then
            header="$line"
            first_line=0
            continue
        fi
        local xy="${line:0:2}"
        if [[ "$xy" == "??" ]]; then
            untracked="?"
        else
            local x="${xy:0:1}" y="${xy:1:1}"
            [[ "$x" != " " && "$x" != "?" ]] && staged="+"
            [[ "$y" != " " && "$y" != "?" ]] && unstaged="*"
        fi
    done <<< "$status_out"

    # Parse branch and ahead/behind from header (e.g. "## main...origin/main [ahead 1, behind 2]")
    local h="${header#\#\# }"
    if [[ "$h" == "HEAD (no branch)"* ]]; then
        branch="@$(GIT_OPTIONAL_LOCKS=0 git rev-parse --short HEAD 2>/dev/null)"
    elif [[ "$h" == "No commits yet on "* ]]; then
        branch="${h#No commits yet on }"
    elif [[ "$h" == "Initial commit on "* ]]; then
        branch="${h#Initial commit on }"
    else
        # Strip tracking info after "..."
        branch="${h%%...*}"
        # Extract ahead/behind counts if bracketed section exists
        if [[ "$h" == *"["*"]"* ]]; then
            local track="${h##*\[}"
            track="${track%%\]*}"
            if [[ "$track" =~ ahead\ ([0-9]+) ]]; then
                ahead="↑${BASH_REMATCH[1]}"
            fi
            if [[ "$track" =~ behind\ ([0-9]+) ]]; then
                behind="↓${BASH_REMATCH[1]}"
            fi
        fi
    fi

    local flags="${staged}${unstaged}${untracked}"
    local div="${ahead}${behind}"
    local info="${branch}${flags}${div:+ ${div}}"
    printf ' \[\033[35m\](%s)\[\033[0m\]' "$info"
}

# Cache IP once at shell startup (avoids subshell fork on every Enter)
_get_ip_address >/dev/null

_build_prompt() {
    # Capture last command exit status FIRST before anything else overwrites $?
    local exit_code=$?

    # Exact ANSI codes harmonized with Tmux's color palette:
    # yellow  -> \033[33m       (Tmux fg=yellow)
    # green   -> \033[32m       (Tmux fg=green)
    # gray    -> \033[38;5;244m (Tmux fg=colour244)
    # red     -> \033[31m       (Tmux fg=red)
    # blue    -> \033[34m       (Tmux fg=blue)
    # cyan    -> \033[36m       (semantic accent for venv/conda)
    # reset   -> \033[0m        (Tmux fg=default)
    local c_reset="\[\033[0m\]"
    local c_yellow="\[\033[33m\]"
    local c_green="\[\033[32m\]"
    local c_gray="\[\033[38;5;244m\]"
    local c_red="\[\033[31m\]"
    local c_blue="\[\033[34m\]"
    local c_cyan="\[\033[36m\]"
    local c_inverted="\[\033[7m\]"

    local ipAddress="${DOTFILES_PROMPT_IP:-${_PROMPT_CACHED_IP:-N/A}}"

    # Python virtualenv or Conda environment (invisible when inactive)
    local venv_prefix=""
    if [[ -n "${VIRTUAL_ENV:-}" ]]; then
        venv_prefix="${c_cyan}(${VIRTUAL_ENV##*/})${c_reset} "
    elif [[ -n "${CONDA_DEFAULT_ENV:-}" ]]; then
        venv_prefix="${c_cyan}(${CONDA_DEFAULT_ENV})${c_reset} "
    fi

    # Optional server badge
    local server_prefix=""
    if [[ -n "${UI_PRES_SERVER:-}" ]]; then
        server_prefix="${c_inverted}${c_red}${UI_PRES_SERVER%%.*}${c_reset} "
    fi

    # Root user highlighted in red, regular user in blue
    local c_user="$c_blue"
    if (( EUID == 0 )); then
        c_user="$c_red"
    fi

    # Git branch + status
    local git_info
    git_info="$(_get_git_info)"

    # Background jobs count (only shown when > 0, zero external forks)
    local jobs_segment="" _jp _jline _jcount=0
    _jp="$(jobs -p 2>/dev/null)"
    if [[ -n "$_jp" ]]; then
        while IFS= read -r _jline; do
            [[ -n "$_jline" ]] && (( _jcount++ ))
        done <<< "$_jp"
        if (( _jcount > 0 )); then
            jobs_segment="${c_yellow}&${_jcount}${c_reset} "
        fi
    fi

    # Non-zero exit status indicator + prompt symbol color
    local err_segment="" c_prompt="$c_gray"
    if (( exit_code != 0 )); then
        err_segment="${c_red}✗${exit_code}${c_reset} "
        c_prompt="$c_red"
    fi

    # Signature 2-line layout:
    # ┌[(venv) path (branch+*? ↑n↓m) | [SERVER] IP | user]
    # └[&2 ✗1 $ 
    PS1="${c_yellow}┌[${c_reset}"
    PS1+="${venv_prefix}${c_green}\w${c_reset}${git_info}"
    PS1+="${c_gray} | ${c_reset}"
    PS1+="${server_prefix}${c_red}${ipAddress}${c_reset}"
    PS1+="${c_gray} | ${c_reset}"
    PS1+="${c_user}\u${c_reset}"
    PS1+="${c_yellow}]${c_reset}\n"
    PS1+="${c_yellow}└[${c_reset}"
    PS1+="${jobs_segment}${err_segment}${c_prompt}\\$ ${c_reset}"
}

# Safely chain PROMPT_COMMAND (supports Bash 5.1+ arrays and legacy strings):
# - Prepends _build_prompt so $? is captured before zoxide/direnv hooks run
# - Appends `history -a` for live cross-session history sync
# - Idempotent across repeated `source ~/.bashrc`
_register_prompt_command() {
    if [[ "$(declare -p PROMPT_COMMAND 2>/dev/null)" == "declare -a "* ]]; then
        local _has_build=0 _has_hist=0 _item
        for _item in "${PROMPT_COMMAND[@]}"; do
            [[ "$_item" == *"_build_prompt"* ]] && _has_build=1
            [[ "$_item" == *"history -a"* ]] && _has_hist=1
        done
        (( _has_build == 0 )) && PROMPT_COMMAND=(_build_prompt "${PROMPT_COMMAND[@]}")
        (( _has_hist == 0 )) && PROMPT_COMMAND+=("history -a")
    else
        local _pc="${PROMPT_COMMAND:-}"
        # Trim leading/trailing semicolons and spaces (e.g. from direnv hook) to prevent `;;` syntax errors
        while [[ "$_pc" == \;* || "$_pc" == " "* ]]; do _pc="${_pc#?}"; done
        while [[ "$_pc" == *\; || "$_pc" == *" " ]]; do _pc="${_pc%?}"; done
        if [[ "$_pc" != *"_build_prompt"* ]]; then
            _pc="_build_prompt${_pc:+; ${_pc}}"
        fi
        if [[ "$_pc" != *"history -a"* ]]; then
            _pc="${_pc}; history -a"
        fi
        PROMPT_COMMAND="$_pc"
    fi
}
_register_prompt_command
unset -f _register_prompt_command
