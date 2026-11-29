# ==============================================================================
# bookmarks.sh - Pure-Bash Directory Bookmarking Helper (Zero Dependencies)
# ==============================================================================
# Commands:
#   mark [name]      Bookmark current directory (defaults to current folder name)
#   jump <name>      Jump to a bookmarked directory (alias: 'j')
#   marks            List all saved bookmarks
#   unmark <name>    Delete a bookmark
#   Tab-completion   Autocompletes bookmark names for 'jump', 'j', and 'unmark'
# ==============================================================================

_BOOKMARKS_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/bash/bookmarks"

# Ensure storage directory exists
mkdir -p "$(dirname "$_BOOKMARKS_FILE")" 2>/dev/null

# Save a directory bookmark
mark() {
    local name="$1"
    if [[ -z "$name" ]]; then
        name="$(basename "$PWD")"
    fi

    # Disallow pipes in name
    name="${name//|/}"

    # Remove existing bookmark with same name if present
    if [[ -f "$_BOOKMARKS_FILE" ]]; then
        grep -v "^${name}|" "$_BOOKMARKS_FILE" > "$_BOOKMARKS_FILE.tmp" 2>/dev/null || true
        mv "$_BOOKMARKS_FILE.tmp" "$_BOOKMARKS_FILE" 2>/dev/null || true
    fi

    echo "${name}|${PWD}" >> "$_BOOKMARKS_FILE"
    printf "\033[32m✔ Bookmarked\033[0m '\033[33m%s\033[0m' -> \033[34m%s\033[0m\n" "$name" "$PWD"
}

# Jump to a saved bookmark
jump() {
    local name="$1"
    if [[ -z "$name" ]]; then
        marks
        return 0
    fi

    if [[ ! -f "$_BOOKMARKS_FILE" ]]; then
        echo "No bookmarks found. Use 'mark [name]' to create one." >&2
        return 1
    fi

    local target
    target=$(awk -F'|' -v n="$name" '$1 == n {print $2}' "$_BOOKMARKS_FILE" | head -n 1)

    if [[ -n "$target" ]]; then
        if [[ -d "$target" ]]; then
            cd "$target" || return
        else
            printf "\033[31mError:\033[0m '%s' points to '\033[34m%s\033[0m' which no longer exists.\n" "$name" "$target" >&2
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
        echo "No bookmarks saved yet. Use 'mark [name]' to bookmark the current directory."
        return 0
    fi

    printf "\033[33m%-20s \033[38;5;244m-> \033[34m%s\033[0m\n" "BOOKMARK" "TARGET DIRECTORY"
    printf "\033[38;5;244m%-20s -- ----------------------------------------\033[0m\n" "--------------------"
    while IFS='|' read -r name path; do
        [[ -z "$name" ]] && continue
        printf "\033[33m%-20s \033[38;5;244m-> \033[34m%s\033[0m\n" "$name" "$path"
    done < "$_BOOKMARKS_FILE"
}

# Delete a bookmark
unmark() {
    local name="$1"
    if [[ -z "$name" ]]; then
        echo "Usage: unmark <bookmark_name>" >&2
        return 1
    fi

    if [[ -f "$_BOOKMARKS_FILE" ]]; then
        if grep -q "^${name}|" "$_BOOKMARKS_FILE" 2>/dev/null; then
            grep -v "^${name}|" "$_BOOKMARKS_FILE" > "$_BOOKMARKS_FILE.tmp" 2>/dev/null || true
            mv "$_BOOKMARKS_FILE.tmp" "$_BOOKMARKS_FILE" 2>/dev/null || true
            printf "\033[32m✔ Removed bookmark\033[0m '\033[33m%s\033[0m'\n" "$name"
        else
            printf "\033[31mError:\033[0m Bookmark '\033[33m%s\033[0m' not found.\n" "$name" >&2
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
