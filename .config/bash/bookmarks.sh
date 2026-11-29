# ==============================================================================
# bookmarks.sh - Unified Pure-Bash Directory Bookmarks (`bm`)
# ==============================================================================
# Usage:
#   bm                        List all bookmarks
#   bm <name>                 Jump to a bookmarked directory
#   bm add                    Bookmark current directory (name = folder basename)
#   bm add <name>             Bookmark current directory under <name>
#   bm add <dir> [name]       Bookmark <dir> (name defaults to dir basename)
#   bm rm <name>              Remove a bookmark
#   bm clear                  Remove all bookmarks
#   bm help                   Show usage
# ==============================================================================

_BOOKMARKS_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/bash/bookmarks"

# Ensure storage directory exists
mkdir -p "$(dirname "$_BOOKMARKS_FILE")" 2>/dev/null

# Clean up legacy alias if upgrading an active shell
unalias j 2>/dev/null || true
unalias bm 2>/dev/null || true

_bm_list() {
    if [[ ! -f "$_BOOKMARKS_FILE" || ! -s "$_BOOKMARKS_FILE" ]]; then
        echo "No bookmarks saved yet. Use 'bm add [dir|name]' to create one."
        return 0
    fi

    printf "\033[33m%-20s \033[38;5;244m-> \033[36m%s\033[0m\n" "BOOKMARK" "TARGET DIRECTORY"
    printf "\033[38;5;244m%-20s -- ----------------------------------------\033[0m\n" "--------------------"
    while IFS='|' read -r name path; do
        [[ -z "$name" ]] && continue
        printf "\033[33m%-20s \033[38;5;244m-> \033[36m%s\033[0m\n" "$name" "$path"
    done < "$_BOOKMARKS_FILE"
}

_bm_add() {
    local target="$PWD"
    local name=""

    if [[ $# -eq 0 ]]; then
        name="$(basename "$PWD")"
    elif [[ -d "$1" ]]; then
        target="$(cd "$1" 2>/dev/null && pwd)" || {
            printf "\033[31mError:\033[0m Cannot access directory '%s'.\n" "$1" >&2
            return 1
        }
        name="${2:-$(basename "$target")}"
    else
        name="$1"
    fi

    # Strip trailing slashes and disallow pipes in name
    name="${name%/}"
    name="${name//|/}"
    if [[ -z "$name" ]]; then
        name="root"
    fi

    # Prevent bookmark names colliding with bm subcommands
    case "$name" in
        add|rm|del|ls|list|clear|help|-a|-d|-h|--help)
            printf "\033[31mError:\033[0m '%s' is a reserved bm subcommand. Choose another name (e.g. bm add . my-%s).\n" "$name" "$name" >&2
            return 1
            ;;
    esac

    # Deduplicate by both bookmark name and target directory
    if [[ -f "$_BOOKMARKS_FILE" ]]; then
        awk -F'|' -v n="$name" -v p="$target" '$1 != n && $2 != p' "$_BOOKMARKS_FILE" >| "$_BOOKMARKS_FILE.tmp" 2>/dev/null || true
        command mv -f "$_BOOKMARKS_FILE.tmp" "$_BOOKMARKS_FILE" 2>/dev/null || true
    fi

    printf '%s|%s\n' "$name" "$target" >> "$_BOOKMARKS_FILE"
    printf "\033[32m✔ Bookmarked\033[0m '\033[33m%s\033[0m' -> \033[36m%s\033[0m\n" "$name" "$target"
}

_bm_rm() {
    local raw="${1:-}"
    local name="${raw%/}"
    if [[ -z "$raw" ]]; then
        echo "Usage: bm rm <bookmark_name>" >&2
        return 1
    fi

    if [[ -f "$_BOOKMARKS_FILE" ]]; then
        if awk -F'|' -v r="$raw" -v n="$name" '$1 == r || $1 == n {found=1; exit} END {exit !found}' "$_BOOKMARKS_FILE" 2>/dev/null; then
            awk -F'|' -v r="$raw" -v n="$name" '$1 != r && $1 != n' "$_BOOKMARKS_FILE" >| "$_BOOKMARKS_FILE.tmp" 2>/dev/null || true
            command mv -f "$_BOOKMARKS_FILE.tmp" "$_BOOKMARKS_FILE" 2>/dev/null || true
            printf "\033[32m✔ Removed bookmark\033[0m '\033[33m%s\033[0m'\n" "$raw"
        else
            printf "\033[31mError:\033[0m Bookmark '\033[33m%s\033[0m' not found.\n" "$raw" >&2
            return 1
        fi
    else
        echo "No bookmarks found." >&2
        return 1
    fi
}

_bm_jump() {
    local name="${1:-}"
    name="${name%/}"

    if [[ ! -f "$_BOOKMARKS_FILE" ]]; then
        echo "No bookmarks found. Use 'bm add [dir|name]' to create one." >&2
        return 1
    fi

    local target
    target=$(awk -F'|' -v n="$name" '$1 == n {print $2; exit}' "$_BOOKMARKS_FILE")

    if [[ -n "$target" ]]; then
        if [[ -d "$target" ]]; then
            cd "$target" || return
        else
            printf "\033[31mError:\033[0m '%s' points to '\033[36m%s\033[0m' which no longer exists.\n" "$name" "$target" >&2
            return 1
        fi
    else
        printf "\033[31mError:\033[0m No bookmark named '\033[33m%s\033[0m'. Run 'bm' to list.\n" "$name" >&2
        return 1
    fi
}

bm() {
    local cmd="${1:-}"
    case "$cmd" in
        ""|ls|list)
            _bm_list
            ;;
        add|-a)
            shift
            _bm_add "$@"
            ;;
        rm|del|-d)
            shift
            _bm_rm "$@"
            ;;
        clear)
            command rm -f "$_BOOKMARKS_FILE"
            printf "\033[32m✔ Cleared all bookmarks.\033[0m\n"
            ;;
        help|-h|--help)
            echo "Usage: bm [command] [args]"
            echo
            echo "  bm                      List all saved bookmarks"
            echo "  bm <name>               Jump to bookmarked directory"
            echo "  bm add                  Bookmark current directory"
            echo "  bm add <name>           Bookmark current directory as <name>"
            echo "  bm add <dir> [name]     Bookmark <dir> (defaults to dir basename)"
            echo "  bm rm <name>            Remove a bookmark"
            echo "  bm clear                Remove all bookmarks"
            ;;
        *)
            _bm_jump "$cmd"
            ;;
    esac
}

# Context-aware Readline Tab Completion for `bm`
_complete_bm() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local prev="${COMP_WORDS[COMP_CWORD-1]}"
    local names=""
    if [[ -f "$_BOOKMARKS_FILE" ]]; then
        names=$(awk -F'|' '{print $1}' "$_BOOKMARKS_FILE" 2>/dev/null)
    fi

    if [[ $COMP_CWORD -eq 1 ]]; then
        COMPREPLY=( $(compgen -W "$names add rm ls clear help" -- "$cur") )
    elif [[ $COMP_CWORD -eq 2 ]]; then
        case "$prev" in
            rm|del|-d)
                COMPREPLY=( $(compgen -W "$names" -- "$cur") )
                ;;
            add|-a)
                COMPREPLY=( $(compgen -d -- "$cur") )
                ;;
        esac
    fi
}

complete -F _complete_bm bm 2>/dev/null || true
