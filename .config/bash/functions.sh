# ==============================================================================
# functions.sh - Reusable, Portable Bash Functions
# ==============================================================================

# Create directory and change into it immediately
mkcd() {
    if [[ -z "$1" ]]; then
        echo "Usage: mkcd <directory_path>" >&2
        return 1
    fi
    mkdir -p "$1" && cd "$1" || return
}

# Universal archive extractor
extract() {
    if [[ -z "$1" ]]; then
        echo "Usage: extract <archive_file>" >&2
        return 1
    fi
    if [[ ! -f "$1" ]]; then
        echo "Error: '$1' is not a valid file" >&2
        return 1
    fi

    case "$1" in
        *.tar.bz2|*.tbz2)   tar xvjf "$1"     ;;
        *.tar.gz|*.tgz)     tar xvzf "$1"     ;;
        *.tar.xz|*.txz)     tar xvJf "$1"     ;;
        *.tar.zst)          tar --zstd -xvf "$1" ;;
        *.tar)              tar xvf "$1"      ;;
        *.bz2)              bunzip2 "$1"      ;;
        *.rar)              unrar x "$1"      ;;
        *.gz)               gunzip "$1"       ;;
        *.zip)              unzip "$1"        ;;
        *.Z)                uncompress "$1"   ;;
        *.7z)               7z x "$1"         ;;
        *.xz)               unxz "$1"         ;;
        *)                  echo "Don't know how to extract '$1'..." >&2; return 1 ;;
    esac
}

# Display active network listening ports
ports() {
    if command -v ss >/dev/null 2>&1; then
        ss -tulanp
    elif command -v netstat >/dev/null 2>&1; then
        netstat -tulanp
    elif command -v lsof >/dev/null 2>&1; then
        lsof -iTCP -sTCP:LISTEN -P -n
    else
        echo "Error: Neither ss, netstat, nor lsof found." >&2
        return 1
    fi
}

# Display local IP addresses and optional public IP
myip() {
    echo "--- Local IP Addresses ---"
    if command -v hostname >/dev/null 2>&1 && hostname -I >/dev/null 2>&1; then
        hostname -I | tr ' ' '\n' | grep -v '^$'
    elif command -v ip >/dev/null 2>&1; then
        ip -4 addr show scope global | awk '/inet/ {print $2}' | cut -d/ -f1
    elif command -v ifconfig >/dev/null 2>&1; then
        ifconfig | awk '/inet / {print $2}' | grep -v '127.0.0.1'
    fi

    if [[ "${1:-}" == "--public" || "${1:-}" == "-p" ]]; then
        echo "--- Public IP Address ---"
        curl -s --connect-timeout 2 ifconfig.me || curl -s --connect-timeout 2 icanhazip.com || echo "Unavailable"
    fi
}

# View manual page inside Vim
vman() {
    if [[ -z "$1" ]]; then
        echo "Usage: vman <command>" >&2
        return 1
    fi
    vim -c "SuperMan $*" 2>/dev/null || man "$@" | vim -R -c 'set ft=man nomod nolist titlestring=man' -
}

# Multi-distro package refresh and cache cleanup
refresh() {
    if command -v apt-get >/dev/null 2>&1; then
        echo "==> Updating Debian/Ubuntu (apt)..."
        sudo apt-get update && sudo apt-get autoremove -y && sudo apt-get clean
    elif command -v dnf >/dev/null 2>&1; then
        echo "==> Updating Fedora/RHEL (dnf)..."
        sudo dnf upgrade --refresh -y && sudo dnf autoremove -y
    elif command -v pacman >/dev/null 2>&1; then
        echo "==> Updating Arch Linux (pacman)..."
        sudo pacman -Syu --noconfirm
    elif command -v apk >/dev/null 2>&1; then
        echo "==> Updating Alpine Linux (apk)..."
        sudo apk update && sudo apk upgrade
    elif command -v brew >/dev/null 2>&1; then
        echo "==> Updating Homebrew..."
        brew update && brew upgrade && brew cleanup
    else
        echo "Error: No supported package manager recognized." >&2
        return 1
    fi
}

# Automatic Tmux window naming when running SSH
ssh() {
    if [[ -n "${TMUX:-}" ]]; then
        local target="" skip_next=0 arg old_name
        for arg in "$@"; do
            if [[ $skip_next -eq 1 ]]; then
                skip_next=0
                continue
            fi
            case "$arg" in
                --) break ;;
                -[bcDEeFIiJLlmOopQRSWw]) skip_next=1 ;;
                -*) continue ;;
                *)
                    target="$arg"
                    break
                    ;;
            esac
        done
        target="${target##*@}" # Strip user@ prefix if present (user@host -> host)
        old_name="$(tmux display-message -p '#W' 2>/dev/null || true)"

        if [[ -n "$target" ]]; then
            tmux rename-window "$target" 2>/dev/null
        fi
        command ssh "$@"
        local rc=$?
        if [[ -n "$old_name" ]]; then
            tmux rename-window "$old_name" 2>/dev/null
        fi
        return $rc
    else
        command ssh "$@"
    fi
}

# ------------------------------------------------------------------------------
# Zero-Plugin Tmux Session Layout Launcher (twork)
# ------------------------------------------------------------------------------
# Usage:
#   twork                      # List built-in and custom layouts
#   twork <layout> [session]   # Launch or attach/switch to workspace
#
# Custom per-server layouts can be placed in:
#   ~/.config/dotfiles-local/tmux/layouts/<name>.sh
#   (Receives $1 = session name, $2 = starting directory)
twork() {
    if ! command -v tmux >/dev/null 2>&1; then
        echo "Error: tmux is not installed." >&2
        return 1
    fi

    local custom_dir="${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles-local/tmux/layouts"
    local layout="${1:-}"
    local session="${2:-$layout}"
    local start_dir="$PWD"

    if [[ -z "$layout" || "$layout" == "-l" || "$layout" == "--list" || "$layout" == "-h" || "$layout" == "--help" ]]; then
        echo "Usage: twork <layout> [session_name]"
        echo
        echo "Built-in layouts:"
        echo "  dev      - code (70/30 split) + shell + git windows"
        echo "  ops      - main (top/bottom split) + logs + sys windows"
        echo "  monitor  - 3-pane monitoring layout + shell window"
        if [[ -d "$custom_dir" ]]; then
            local f found=0
            for f in "$custom_dir"/*.sh; do
                [[ -f "$f" ]] || continue
                if [[ $found -eq 0 ]]; then
                    echo
                    echo "Custom layouts ($custom_dir):"
                    found=1
                fi
                printf "  %s\n" "$(basename "$f" .sh)"
            done
        fi
        return 0
    fi

    # If session already exists, attach or switch directly
    if tmux has-session -t "$session" 2>/dev/null; then
        if [[ -n "${TMUX:-}" ]]; then
            tmux switch-client -t "$session"
        else
            tmux attach-session -t "$session"
        fi
        return 0
    fi

    # Check custom per-server layout first (allows overriding built-ins)
    if [[ -f "$custom_dir/${layout}.sh" ]]; then
        # shellcheck source=/dev/null
        source "$custom_dir/${layout}.sh" "$session" "$start_dir"
    else
        case "$layout" in
            dev)
                tmux new-session -d -s "$session" -n "code" -c "$start_dir"
                tmux split-window -h -p 30 -t "${session}:code" -c "$start_dir"
                tmux new-window -t "$session" -n "shell" -c "$start_dir"
                tmux new-window -t "$session" -n "git" -c "$start_dir"
                tmux select-window -t "${session}:code"
                tmux select-pane -t "${session}:code.1"
                ;;
            ops)
                tmux new-session -d -s "$session" -n "main" -c "$start_dir"
                tmux split-window -v -p 35 -t "${session}:main" -c "$start_dir"
                tmux new-window -t "$session" -n "logs" -c "$start_dir"
                tmux new-window -t "$session" -n "sys" -c "$start_dir"
                tmux select-window -t "${session}:main"
                tmux select-pane -t "${session}:main.1"
                ;;
            monitor)
                tmux new-session -d -s "$session" -n "mon" -c "$start_dir"
                tmux split-window -h -t "${session}:mon" -c "$start_dir"
                tmux split-window -v -t "${session}:mon" -c "$start_dir"
                tmux new-window -t "$session" -n "shell" -c "$start_dir"
                tmux select-window -t "${session}:mon"
                tmux select-pane -t "${session}:mon.1"
                ;;
            *)
                echo "Error: Unknown layout '$layout'. Run 'twork --list' to see available layouts." >&2
                return 1
                ;;
        esac
    fi

    if [[ -n "${TMUX:-}" ]]; then
        tmux switch-client -t "$session"
    else
        tmux attach-session -t "$session"
    fi
}

_complete_twork() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    [[ $COMP_CWORD -gt 1 ]] && return
    local layouts="dev ops monitor"
    local custom_dir="${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles-local/tmux/layouts"
    if [[ -d "$custom_dir" ]]; then
        local f
        for f in "$custom_dir"/*.sh; do
            [[ -f "$f" ]] && layouts+=" $(basename "$f" .sh)"
        done
    fi
    COMPREPLY=( $(compgen -W "$layouts" -- "$cur") )
}
complete -F _complete_twork twork 2>/dev/null || true

# ------------------------------------------------------------------------------
# Server Tools: Backups, Local HTTP Serve, and Rsync Helpers
# ------------------------------------------------------------------------------

# Instant timestamped backup copy of a file or directory
bak() {
    if [[ -z "$1" || ! -e "$1" ]]; then
        echo "Usage: bak <file_or_directory>" >&2
        return 1
    fi
    local target="${1%/}"
    local timestamp
    timestamp="$(date +%Y%m%d_%H%M%S)"
    cp -r "$target" "${target}.bak.${timestamp}" && \
        printf "\033[32m✔ Backed up:\033[0m %s -> \033[33m%s\033[0m\n" "$target" "${target}.bak.${timestamp}"
}

# Lightweight HTTP server with multiple fallbacks
serve() {
    local port="${1:-8000}"
    local ip
    ip=$(_get_ip_address 2>/dev/null)
    echo "==> Serving '$PWD' on http://${ip:-localhost}:$port"
    if command -v python3 >/dev/null 2>&1; then
        python3 -m http.server "$port"
    elif command -v python >/dev/null 2>&1; then
        python -m SimpleHTTPServer "$port"
    elif command -v busybox >/dev/null 2>&1; then
        busybox httpd -f -p "$port" -h "$PWD"
    elif command -v ruby >/dev/null 2>&1; then
        ruby -run -ehttpd . -p"$port"
    else
        echo "Error: Neither python3, python, busybox, nor ruby found." >&2
        return 1
    fi
}

# Push a file or directory to a remote server using rsync
sync-to() {
    if [[ $# -lt 2 ]]; then
        echo "Usage: sync-to <local_path> <remote_host> [remote_dest_path]" >&2
        echo "Example: sync-to config.yaml node-01 ~/config.yaml" >&2
        return 1
    fi
    local local_path="$1"
    local remote_host="$2"
    local remote_dest="${3:-./}"

    if [[ ! -e "$local_path" ]]; then
        echo "Error: Local path '$local_path' does not exist." >&2
        return 1
    fi

    echo "==> Syncing '$local_path' -> '${remote_host}:${remote_dest}'..."
    rsync -avzP --human-readable "$local_path" "${remote_host}:${remote_dest}"
}

# Pull a file or directory from a remote server using rsync
sync-from() {
    if [[ $# -lt 2 ]]; then
        echo "Usage: sync-from <remote_host> <remote_path> [local_dest_path]" >&2
        echo "Example: sync-from node-01 /var/log/app.log ./" >&2
        return 1
    fi
    local remote_host="$1"
    local remote_path="$2"
    local local_dest="${3:-./}"

    echo "==> Pulling '${remote_host}:${remote_path}' -> '$local_dest'..."
    rsync -avzP --human-readable "${remote_host}:${remote_path}" "$local_dest"
}

# Broadcast a file or directory to multiple servers
sync-cluster() {
    if [[ $# -lt 3 ]]; then
        echo "Usage: sync-cluster <local_path> <remote_dest> <host1> <host2> [host3...]" >&2
        echo "Example: sync-cluster ./install.sh ~/ node-01 node-02 node-03" >&2
        return 1
    fi
    local local_path="$1"
    local remote_dest="$2"
    shift 2

    if [[ ! -e "$local_path" ]]; then
        echo "Error: Local path '$local_path' does not exist." >&2
        return 1
    fi

    for host in "$@"; do
        echo "------------------------------------------------------------"
        echo "==> Deploying to $host..."
        rsync -avzP --human-readable "$local_path" "${host}:${remote_dest}" || echo "Warning: Failed to sync to $host" >&2
    done
}

# Tab completion for SSH and rsync hostnames from ~/.ssh/config & known_hosts
_complete_ssh_hosts() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local hosts=()
    if [[ -f "$HOME/.ssh/config" ]]; then
        hosts+=( $(grep -iE '^Host[[:space:]]+' "$HOME/.ssh/config" 2>/dev/null | grep -v '[*?]' | awk '{$1=""; print $0}') )
    fi
    if [[ -f "$HOME/.ssh/known_hosts" ]]; then
        hosts+=( $(awk '{print $1}' "$HOME/.ssh/known_hosts" 2>/dev/null | cut -d, -f1 | grep -v '[*?\[]') )
    fi
    COMPREPLY=( $(compgen -W "${hosts[*]}" -- "$cur") )
}

complete -F _complete_ssh_hosts ssh 2>/dev/null || true
complete -F _complete_ssh_hosts sync-to 2>/dev/null || true
complete -F _complete_ssh_hosts sync-from 2>/dev/null || true

