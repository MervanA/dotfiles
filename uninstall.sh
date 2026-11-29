#!/usr/bin/env bash
# ==============================================================================
# uninstall.sh - Safe Dotfiles Uninstaller (Supports Both Copy & Symlink Modes)
# ==============================================================================
# Usage:
#   ./uninstall.sh              # Remove installed dotfiles from $HOME
#   ./uninstall.sh --restore    # Remove dotfiles and restore latest backup
#   ./uninstall.sh --dry-run    # Preview actions without making changes
#   ./uninstall.sh --help       # Show usage
# ==============================================================================

set -euo pipefail

# Colors for output
if [[ -t 1 ]]; then
    C_RESET="\033[0m"
    C_GREEN="\033[1;32m"
    C_BLUE="\033[1;34m"
    C_YELLOW="\033[1;33m"
    C_RED="\033[1;31m"
    C_CYAN="\033[1;36m"
else
    C_RESET=""
    C_GREEN=""
    C_BLUE=""
    C_YELLOW=""
    C_RED=""
    C_CYAN=""
fi

DRY_RUN=0
RESTORE=0

for arg in "$@"; do
    case "$arg" in
        -n|--dry-run)
            DRY_RUN=1
            ;;
        -r|--restore)
            RESTORE=1
            ;;
        -h|--help)
            echo "Usage: $0 [OPTIONS]"
            echo
            echo "Removes the dotfiles deployed by install.sh (both copied and symlinked)."
            echo "User state (history, bookmarks, vim undo) and ~/.moshellrc are never deleted."
            echo
            echo "Options:"
            echo "  -r, --restore   Restore original files from the most recent ~/.dotfiles_backup/"
            echo "  -n, --dry-run   Simulate uninstallation without removing or moving files"
            echo "  -h, --help      Display this help message"
            exit 0
            ;;
        *)
            echo "Unknown option: $arg" >&2
            exit 1
            ;;
    esac
done

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

log_info()    { printf "${C_BLUE}==>${C_RESET} %s\n" "$*"; }
log_remove()  { printf "  ${C_RED}[REMOVE]${C_RESET} %s\n" "$*"; }
log_restore() { printf "  ${C_GREEN}[RESTORE]${C_RESET} %s\n" "$*"; }
log_keep()    { printf "  ${C_YELLOW}[KEEP]${C_RESET} %s\n" "$*"; }
log_skip()    { printf "  ${C_CYAN}[SKIP]${C_RESET} %s\n" "$*"; }

# Remove a managed path (either a symlink into this repo, or a copied file/dir)
remove_item() {
    local expected_src="$1"
    local dest="$2"

    if [[ ! -e "$dest" && ! -L "$dest" ]]; then
        log_skip "$dest (not present)"
        return
    fi

    # If it is a symlink, only remove if it points into this repo (or is broken)
    if [[ -L "$dest" ]]; then
        local current_target
        current_target="$(readlink "$dest")"
        if [[ "$current_target" == "$expected_src" || "$current_target" == "$DOTFILES_DIR/"* || ! -e "$dest" ]]; then
            if [[ $DRY_RUN -eq 1 ]]; then
                log_remove "Would remove symlink $dest -> $current_target"
            else
                rm -f "$dest"
                log_remove "Removed symlink $dest -> $current_target"
            fi
        else
            log_keep "$dest points elsewhere ($current_target) — leaving untouched"
        fi
        return
    fi

    # Guard against deleting the repo itself if uninstall.sh was run directly from $HOME
    if [[ "$DOTFILES_DIR" == "$HOME" ]]; then
        log_keep "$dest (running directly inside \$HOME — refusing to delete source)"
        return
    fi

    # Copied file or directory
    if [[ $DRY_RUN -eq 1 ]]; then
        log_remove "Would remove $dest"
    else
        rm -rf "$dest"
        log_remove "Removed $dest"
    fi
}

# Find the best backup directory under ~/.dotfiles_backup (preferring 'original')
latest_backup_dir() {
    local backup_root="$HOME/.dotfiles_backup"
    if [[ ! -d "$backup_root" ]]; then
        return 1
    fi
    if [[ -d "$backup_root/original" ]]; then
        echo "$backup_root/original"
        return 0
    fi
    local latest
    latest="$(ls -1d "$backup_root"/*/ 2>/dev/null | sort | tail -n 1 || true)"
    latest="${latest%/}"
    if [[ -n "$latest" && -d "$latest" ]]; then
        echo "$latest"
        return 0
    fi
    return 1
}

restore_from_backup() {
    local backup_dir="$1"
    local rel_path="$2"
    local src="$backup_dir/$rel_path"
    local dest="$HOME/$rel_path"

    if [[ ! -e "$src" && ! -L "$src" ]]; then
        return
    fi

    if [[ -e "$dest" || -L "$dest" ]]; then
        if [[ $DRY_RUN -eq 1 && "$DOTFILES_DIR" != "$HOME" ]]; then
            log_restore "Would restore $src -> $dest"
            return
        fi
        log_keep "Cannot restore $dest (target already exists)"
        return
    fi

    if [[ $DRY_RUN -eq 1 ]]; then
        log_restore "Would restore $src -> $dest"
    else
        mkdir -p "$(dirname "$dest")"
        mv "$src" "$dest"
        log_restore "$src -> $dest"
    fi
}

echo "========================================================================"
echo " Modern Dotfiles Uninstaller"
echo " Source: $DOTFILES_DIR"
echo " Target: $HOME"
[[ $DRY_RUN -eq 1 ]] && echo " Mode:   DRY-RUN (Simulated)"
[[ $RESTORE -eq 1 ]] && echo " Action: Remove + Restore latest backup"
echo "========================================================================"

log_info "Removing configuration directories..."
remove_item "$DOTFILES_DIR/.config/bash" "$HOME/.config/bash"
remove_item "$DOTFILES_DIR/.config/tmux" "$HOME/.config/tmux"
remove_item "$DOTFILES_DIR/.config/vim"  "$HOME/.config/vim"
remove_item "$DOTFILES_DIR/.config/git"  "$HOME/.config/git"

log_info "Removing home directory entrypoints..."
remove_item "$DOTFILES_DIR/.bashrc"              "$HOME/.bashrc"
remove_item "$DOTFILES_DIR/.bash_profile"        "$HOME/.bash_profile"
remove_item "$DOTFILES_DIR/.vimrc"               "$HOME/.vimrc"
remove_item "$DOTFILES_DIR/.local/bin/tmux-copy" "$HOME/.local/bin/tmux-copy"
remove_item "$DOTFILES_DIR/uninstall.sh"         "$HOME/.local/bin/dotfiles-uninstall"

if [[ $RESTORE -eq 1 ]]; then
    echo "------------------------------------------------------------------------"
    if LATEST_BACKUP="$(latest_backup_dir)"; then
        log_info "Restoring originals from $LATEST_BACKUP..."
        for rel in .config/bash .config/tmux .config/vim .config/git .bashrc .bash_profile .vimrc .local/bin/tmux-copy; do
            restore_from_backup "$LATEST_BACKUP" "$rel"
        done
    else
        log_skip "No backups found under $HOME/.dotfiles_backup/"
    fi
fi

echo "------------------------------------------------------------------------"
if [[ $DRY_RUN -eq 1 ]]; then
    echo "Dry-run complete. No changes were made."
else
    echo "Uninstallation complete."
    if [[ $RESTORE -eq 0 ]] && [[ -d "$HOME/.dotfiles_backup" ]]; then
        echo "Tip: Run 'dotfiles-uninstall --restore' (or inspect ~/.dotfiles_backup/) to restore prior configs."
    fi
    echo "Note: Runtime state (~/.local/state/), local overrides (~/.config/dotfiles-local/), and ~/.moshellrc were preserved."
fi
echo "========================================================================"
