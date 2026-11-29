# ==============================================================================
# bookmarks.sh - Pure-Bash Directory Bookmarking Helper (Zero Dependencies)
# ==============================================================================
# Commands:
#   mark                  Bookmark current directory (name = folder basename)
#   mark <name>           Bookmark current directory under <name>
#   mark <dir> [name]     Bookmark <dir> (name defaults to dir basename)
#   jump <name>           Jump to a bookmarked directory (alias: 'j')
#   marks                 List all saved bookmarks
#   unmark <name>         Delete a bookmark
#   Tab-completion        Autocompletes bookmark names for 'jump', 'j', and 'unmark'
# ==============================================================================

_BOOKMARKS_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/bash/bookmarks"

# Ensure storage directory exists
mkdir -p "$(dirname "$_BOOKMARKS_FILE")" 2>/dev/null

# Save a directory bookmark (deduplicates by name and target path)
mark() {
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

    # Remove any existing bookmark with the same name OR same target path
    # (uses >| for noclobber safety and `command mv -f` to bypass `mv -iv` alias)
    if [[ -f "$_BOOKMARKS_FILE" ]]; then
        awk -F'|' -v n="$name" -v p="$target" '$1 != n && $2 != p' "$_BOOKMARKS_FILE" >| "$_BOOKMARKS_FILE.tmp" 2>/dev/null || true
        command mv -f "$_BOOKMARKS_FILE.tmp" "$_BOOKMARKS_FILE" 2>/dev/null || true
    fi

    printf '%s|%s\n' "$name" "$target" >> "$_BOOKMARKS_FILE"
    printf "\033[32m✔ Bookmarked\033[0m '\033[33m%s\033[0m' -> \033[36m%s\033[0m\n" "$name" "$target"
}

# Jump to a saved bookmark
jump() {
    local name="${1:-}"
    name="${name%/}"
    if [[ -z "$name" ]]; then
        marks
        return 0
    fi

    if [[ ! -f "$_BOOKMARKS_FILE" ]]; then
        echo "No bookmarks found. Use 'mark [name]' to create one." >&2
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
        printf "\033[31mError:\033[0m No bookmark named '\033[33m%s\033[0m'. Run 'marks' to list.\n" "$name" >&2
        return 1
    fi
}
alias j='jump'

# List all bookmarks
marks() {
    if [[ ! -f "$_BOOKMARKS_FILE" || ! -s "$_BOOKMARKS_FILE" ]]; then
        echo "No bookmarks saved yet. Use 'mark [dir|name]' to create one."
        return 0
    fi

    printf "\033[33m%-20s \033[38;5;244m-> \033[36m%s\033[0m\n" "BOOKMARK" "TARGET DIRECTORY"
    printf "\033[38;5;244m%-20s -- ----------------------------------------\033[0m\n" "--------------------"
    while IFS='|' read -r name path; do
        [[ -z "$name" ]] && continue
        printf "\033[33m%-20s \033[38;5;244m-> \033[36m%s\033[0m\n" "$name" "$path"
    done < "$_BOOKMARKS_FILE"
}

# Delete a bookmark (matches exact name or stripped trailing slash)
unmark() {
    local raw="${1:-}"
    local name="${raw%/}"
    if [[ -z "$raw" ]]; then
        echo "Usage: unmark <bookmark_name>" >&2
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
    fi
}

# Readline Tab Completion for bookmark names
_complete_bookmarks() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    if [[ -f "$_BOOKMARKS_FILE" ]]; then
        local names
        names=$(awk -F'|' '{print $1}' "$_BOOKMARKS_FILE" 2>/dev/null)
        COMPREPLY=( $(compgen -W "$names" -- "$cur") )
    fi
}

complete -F _complete_bookmarks jump
complete -F _complete_bookmarks j
complete -F _complete_bookmarks unmark
