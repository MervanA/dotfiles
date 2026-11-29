#!/usr/bin/env bash
# ==============================================================================
# install.sh - Drag-and-Drop Dotfiles Installer (Copy by Default, Optional Symlink)
# ==============================================================================
# Usage:
#   ./install.sh              # Copy all configs into $HOME & backup existing files
#   ./install.sh --clean      # Copy into $HOME, then delete this drop folder
#   ./install.sh --symlink    # Create live symlinks instead of copies (for dev box)
#   ./install.sh --dry-run    # Preview actions without making changes
#   ./install.sh --help       # Show usage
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

MODE="copy"
CLEAN=0
DRY_RUN=0
BACKUP_DIR=""
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"

# Parse CLI arguments
for arg in "$@"; do
    case "$arg" in
        -c|--clean)
            CLEAN=1
            ;;
        -s|--symlink)
            MODE="symlink"
            ;;
        -n|--dry-run)
            DRY_RUN=1
            ;;
        -h|--help)
            echo "Usage: $0 [OPTIONS]"
            echo
            echo "By default, copies all dotfiles into \$HOME (backing up existing files first)"
            echo "so you can safely delete the dropped dotfiles folder afterward."
            echo
            echo "Options:"
            echo "  -c, --clean     Delete this dotfiles folder after copying (refuses if .git exists)"
            echo "  -s, --symlink   Use live symlinks instead of copying (ideal for dev machine)"
            echo "  -n, --dry-run   Simulate installation without modifying any files"
            echo "  -h, --help      Display this help message"
            exit 0
            ;;
        *)
            echo "Unknown option: $arg" >&2
            exit 1
            ;;
    esac
done

if [[ "$MODE" == "symlink" && $CLEAN -eq 1 ]]; then
    echo "Error: --clean cannot be combined with --symlink (deleting the source would break symlinks)." >&2
    exit 1
fi

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

log_info()    { printf "${C_BLUE}==>${C_RESET} %s\n" "$*"; }
log_ok()      { printf "  ${C_GREEN}[%s]${C_RESET} %s\n" "$1" "$2"; }
log_skip()    { printf "  ${C_CYAN}[SKIP]${C_RESET} %s\n" "$*"; }
log_backup()  { printf "  ${C_YELLOW}[BACKUP]${C_RESET} %s\n" "$*"; }
log_warn()    { printf "${C_YELLOW}WARNING:${C_RESET} %s\n" "$*"; }

# Backup an existing destination path into ~/.dotfiles_backup/original/ (first install)
# or ~/.dotfiles_backup/<timestamp>/ (subsequent upgrades), preserving the true original.
backup_existing() {
    local dest="$1"

    if [[ -z "$BACKUP_DIR" ]]; then
        if [[ ! -d "$HOME/.dotfiles_backup/original" ]]; then
            BACKUP_DIR="$HOME/.dotfiles_backup/original"
        else
            BACKUP_DIR="$HOME/.dotfiles_backup/$TIMESTAMP"
        fi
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
}

# Deploy a file or directory (copy by default, or symlink with --symlink)
deploy_item() {
    local src="$1"
    local dest="$2"

    if [[ ! -e "$src" ]]; then
        log_warn "Source '$src' does not exist. Skipping."
        return
    fi

    # Guard against self-overwrite / self-referencing symlink loops (e.g. run inside $HOME)
    if [[ "$src" == "$dest" ]] || [[ -e "$dest" && ! -L "$dest" && "$src" -ef "$dest" ]]; then
        log_skip "$dest (already in place at destination)"
        return
    fi

    # Ensure parent directory exists
    local dest_parent
    dest_parent="$(dirname "$dest")"
    if [[ ! -d "$dest_parent" ]]; then
        if [[ $DRY_RUN -eq 1 ]]; then
            log_info "Would create directory: $dest_parent"
        else
            mkdir -p "$dest_parent"
        fi
    fi

    if [[ "$MODE" == "symlink" ]]; then
        if [[ -L "$dest" ]] && [[ "$(readlink "$dest")" == "$src" ]]; then
            log_skip "$dest -> already correctly linked"
            return
        fi

        if [[ -e "$dest" || -L "$dest" ]]; then
            backup_existing "$dest"
        fi

        if [[ $DRY_RUN -eq 1 ]]; then
            log_ok "LINK" "Would link $dest -> $src"
        else
            ln -s "$src" "$dest"
            log_ok "LINK" "$dest -> $src"
        fi
    else
        # Copy mode: back up anything currently at $dest, then copy cleanly
        if [[ -e "$dest" || -L "$dest" ]]; then
            backup_existing "$dest"
        fi

        if [[ $DRY_RUN -eq 1 ]]; then
            log_ok "COPY" "Would copy $src -> $dest"
        else
            cp -R "$src" "$dest"
            log_ok "COPY" "$src -> $dest"
        fi
    fi
}

echo "========================================================================"
echo " Modern Dotfiles Installer"
echo " Source: $DOTFILES_DIR"
echo " Target: $HOME"
echo " Mode:   ${MODE^^}$([[ $DRY_RUN -eq 1 ]] && echo ' (DRY-RUN)' || true)$([[ $CLEAN -eq 1 ]] && echo ' + CLEAN' || true)"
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
log_info "Deploying configuration directories..."
deploy_item "$DOTFILES_DIR/.config/bash" "$HOME/.config/bash"
deploy_item "$DOTFILES_DIR/.config/tmux" "$HOME/.config/tmux"
deploy_item "$DOTFILES_DIR/.config/vim"  "$HOME/.config/vim"
deploy_item "$DOTFILES_DIR/.config/git"  "$HOME/.config/git"

# 3. Deploy home directory entrypoints & helpers
log_info "Deploying home directory entrypoints..."
deploy_item "$DOTFILES_DIR/.bashrc"              "$HOME/.bashrc"
deploy_item "$DOTFILES_DIR/.bash_profile"        "$HOME/.bash_profile"
deploy_item "$DOTFILES_DIR/.vimrc"               "$HOME/.vimrc"
deploy_item "$DOTFILES_DIR/.local/bin/tmux-copy" "$HOME/.local/bin/tmux-copy"
deploy_item "$DOTFILES_DIR/uninstall.sh"         "$HOME/.local/bin/dotfiles-uninstall"

# Ensure helper scripts are executable (even if uploaded via WinSCP/FAT)
if [[ $DRY_RUN -eq 0 ]]; then
    [[ -f "$HOME/.local/bin/tmux-copy" ]]          && chmod +x "$HOME/.local/bin/tmux-copy" 2>/dev/null || true
    [[ -f "$HOME/.local/bin/dotfiles-uninstall" ]] && chmod +x "$HOME/.local/bin/dotfiles-uninstall" 2>/dev/null || true
fi

# 4. Optional cleanup of the dropped source folder
if [[ $CLEAN -eq 1 ]]; then
    echo "------------------------------------------------------------------------"
    if [[ "$DOTFILES_DIR" == "$HOME" || "$DOTFILES_DIR" == "/" ]]; then
        log_warn "Refusing to delete '$DOTFILES_DIR' (unsafe target)."
    elif [[ -d "$DOTFILES_DIR/.git" ]]; then
        log_warn "Refusing to delete '$DOTFILES_DIR' because it contains a .git repository."
    elif [[ $DRY_RUN -eq 1 ]]; then
        log_ok "CLEAN" "Would delete source folder: $DOTFILES_DIR"
    else
        cd "$HOME"
        rm -rf "$DOTFILES_DIR"
        log_ok "CLEAN" "Deleted source folder: $DOTFILES_DIR"
    fi
fi

echo "------------------------------------------------------------------------"
if [[ $DRY_RUN -eq 1 ]]; then
    echo "Dry-run complete. No changes were made."
else
    if [[ -n "$BACKUP_DIR" ]]; then
        echo "Existing files were safely backed up to: $BACKUP_DIR"
    fi
    echo "Installation finished successfully!"
    if [[ "$MODE" == "copy" && $CLEAN -eq 0 && "$DOTFILES_DIR" != "$HOME" && ! -d "$DOTFILES_DIR/.git" ]]; then
        echo "All files were copied into \$HOME — you can now safely delete '$DOTFILES_DIR'."
    fi
    echo "Start a new shell or run: source ~/.bashrc"
fi
echo "========================================================================"
