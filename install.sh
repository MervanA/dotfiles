#!/usr/bin/env bash
# ==============================================================================
# install.sh - Idempotent, Safe Symlink Installer for Dotfiles
# ==============================================================================
# Usage:
#   ./install.sh             # Install / update symlinks
#   ./install.sh --dry-run   # Preview actions without making changes
#   ./install.sh --help      # Show usage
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
BACKUP_DIR=""
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"

# Parse CLI arguments
for arg in "$@"; do
    case "$arg" in
        -n|--dry-run)
            DRY_RUN=1
            ;;
        -h|--help)
            echo "Usage: $0 [OPTIONS]"
            echo
            echo "Options:"
            echo "  -n, --dry-run   Simulate the installation without creating links or modifying files"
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
log_ok()      { printf "  ${C_GREEN}[LINK]${C_RESET} %s\n" "$*"; }
log_skip()    { printf "  ${C_CYAN}[SKIP]${C_RESET} %s\n" "$*"; }
log_backup()  { printf "  ${C_YELLOW}[BACKUP]${C_RESET} %s\n" "$*"; }
log_warn()    { printf "${C_YELLOW}WARNING:${C_RESET} %s\n" "$*"; }

# Function to safely create a symlink with automatic backup
link_file() {
    local src="$1"
    local dest="$2"

    if [[ ! -e "$src" ]]; then
        log_warn "Source file '$src' does not exist. Skipping."
        return
    fi

    # Guard against self-referencing symlink loops (e.g. when running directly inside $HOME)
    if [[ "$src" == "$dest" ]] || [[ -e "$dest" && "$src" -ef "$dest" ]]; then
        log_skip "$dest (already in place at destination)"
        return
    fi

    # Destination directory creation
    local dest_parent
    dest_parent="$(dirname "$dest")"
    if [[ ! -d "$dest_parent" ]]; then
        if [[ $DRY_RUN -eq 1 ]]; then
            log_info "Would create directory: $dest_parent"
        else
            mkdir -p "$dest_parent"
        fi
    fi

    # Check if destination already points to the correct target
    if [[ -L "$dest" ]] && [[ "$(readlink "$dest")" == "$src" ]]; then
        log_skip "$dest -> already correctly linked"
        return
    fi

    # If destination exists (file, directory, or wrong symlink), back it up
    if [[ -e "$dest" || -L "$dest" ]]; then
        if [[ -z "$BACKUP_DIR" ]]; then
            BACKUP_DIR="$HOME/.dotfiles_backup/$TIMESTAMP"
        fi

        local backup_target="$BACKUP_DIR/${dest#$HOME/}"
        local backup_parent
        backup_parent="$(dirname "$backup_target")"

        if [[ $DRY_RUN -eq 1 ]]; then
            log_backup "Would backup existing '$dest' to '$backup_target'"
        else
            mkdir -p "$backup_parent"
            mv "$dest" "$backup_target"
            log_backup "Moved '$dest' to '$backup_target'"
        fi
    fi

    # Create the symlink
    if [[ $DRY_RUN -eq 1 ]]; then
        log_ok "Would link $dest -> $src"
    else
        ln -s "$src" "$dest"
        log_ok "$dest -> $src"
    fi
}

echo "========================================================================"
echo " Modern Dotfiles Installer"
echo " Source: $DOTFILES_DIR"
echo " Target: $HOME"
[[ $DRY_RUN -eq 1 ]] && echo " Mode:   DRY-RUN (Simulated)"
echo "========================================================================"

# 1. Ensure runtime state directories exist
if [[ $DRY_RUN -eq 0 ]]; then
    mkdir -p "$HOME/.config" \
             "$HOME/.local/bin" \
             "$HOME/.local/state/bash" \
             "$HOME/.local/state/vim/undo" \
             "$HOME/.local/state/vim/swap" \
             "$HOME/.local/state/vim/backup" 2>/dev/null || true
fi

# 2. Deploy XDG configuration folders
log_info "Linking configuration directories..."
link_file "$DOTFILES_DIR/.config/bash" "$HOME/.config/bash"
link_file "$DOTFILES_DIR/.config/tmux" "$HOME/.config/tmux"
link_file "$DOTFILES_DIR/.config/vim"  "$HOME/.config/vim"
link_file "$DOTFILES_DIR/.config/git"  "$HOME/.config/git"

# 3. Deploy home directory entrypoints
log_info "Linking home directory entry points..."
link_file "$DOTFILES_DIR/.bashrc"        "$HOME/.bashrc"
link_file "$DOTFILES_DIR/.bash_profile" "$HOME/.bash_profile"
# Legacy fallback symlink for systems running older Vim builds
link_file "$DOTFILES_DIR/.config/vim/vimrc" "$HOME/.vimrc"
# Clipboard helper
link_file "$DOTFILES_DIR/.local/bin/tmux-copy" "$HOME/.local/bin/tmux-copy"

echo "------------------------------------------------------------------------"
if [[ $DRY_RUN -eq 1 ]]; then
    echo "Dry-run complete. No changes were made."
else
    if [[ -n "$BACKUP_DIR" ]]; then
        echo "Existing files were safely backed up to: $BACKUP_DIR"
    fi
    echo "Installation finished successfully!"
    echo "Start a new shell or run: source ~/.bashrc"
fi
echo "========================================================================"
