#!/usr/bin/env bash
# ==============================================================================
# pack.sh - Build Clean, Offline-Ready Dotfiles Packages
# ==============================================================================
# Generates two clean artifacts in ./dist/ (strictly excluding .git, .moshellrc,
# and any *.local files):
#   1. dist/dotfiles-bundle.sh  (1-file self-extracting installer — recommended)
#   2. dist/dotfiles.tar.gz     (clean portable tarball)
#
# Usage:
#   ./pack.sh
# ==============================================================================

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DIST_DIR="$DOTFILES_DIR/dist"
TARBALL="$DIST_DIR/dotfiles.tar.gz"
BUNDLE="$DIST_DIR/dotfiles-bundle.sh"

# Strict allow-list: only these clean config paths are ever packaged
INCLUDE_ITEMS=(
    ".config/bash"
    ".config/tmux"
    ".config/vim"
    ".config/git"
    ".local/bin/tmux-copy"
    ".bashrc"
    ".bash_profile"
    "install.sh"
    "uninstall.sh"
)

mkdir -p "$DIST_DIR"

echo "==> Packaging clean dotfiles from $DOTFILES_DIR..."

# Build clean gzipped tarball (strictly allow-listed; never includes .git or .moshellrc)
tar -czf "$TARBALL" -C "$DOTFILES_DIR" "${INCLUDE_ITEMS[@]}"

# Build 1-file self-extracting ASCII-safe bundle
cat <<'HEADER' > "$BUNDLE"
#!/usr/bin/env bash
# ==============================================================================
# dotfiles-bundle.sh - Self-Extracting Offline Dotfiles Installer
# ==============================================================================
# Usage:
#   bash dotfiles-bundle.sh                # Install into $HOME (backs up existing)
#   bash dotfiles-bundle.sh --self-delete  # Install and delete this bundle file
#   bash dotfiles-bundle.sh --dry-run      # Preview actions without modifying files
# ==============================================================================
set -euo pipefail

SELF_DELETE=0
INSTALL_ARGS=()
SELF_PATH="${BASH_SOURCE[0]}"

for arg in "$@"; do
    case "$arg" in
        --self-delete)
            SELF_DELETE=1
            ;;
        -h|--help)
            echo "Usage: bash $0 [OPTIONS]"
            echo
            echo "Extracts dotfiles to a temporary directory, runs install.sh, and cleans up."
            echo
            echo "Options:"
            echo "  --self-delete   Delete this bundle file after a successful install"
            echo "  -n, --dry-run   Preview installation without modifying any files"
            echo "  -h, --help      Display this help message"
            exit 0
            ;;
        *)
            INSTALL_ARGS+=("$arg")
            ;;
    esac
done

WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-install.XXXXXX")"
trap 'rm -rf "$WORK_DIR"' EXIT

PAYLOAD_LINE="$(awk '/^__PAYLOAD_BELOW__$/ {print NR + 1; exit 0}' "$SELF_PATH")"
tail -n +"$PAYLOAD_LINE" "$SELF_PATH" | tr -d '\r' | base64 -d | tar -xzf - -C "$WORK_DIR"

chmod +x "$WORK_DIR/install.sh" "$WORK_DIR/uninstall.sh" 2>/dev/null || true
"$WORK_DIR/install.sh" "${INSTALL_ARGS[@]}"

if [[ $SELF_DELETE -eq 1 ]]; then
    # Only delete bundle if not in dry-run mode
    is_dry=0
    for a in "${INSTALL_ARGS[@]}"; do
        [[ "$a" == "-n" || "$a" == "--dry-run" ]] && is_dry=1
    done
    if [[ $is_dry -eq 0 && -f "$SELF_PATH" ]]; then
        rm -f "$SELF_PATH"
        echo "Deleted bundle: $SELF_PATH"
    fi
fi

exit 0
__PAYLOAD_BELOW__
HEADER

base64 "$TARBALL" >> "$BUNDLE"
chmod +x "$BUNDLE"

TAR_SIZE="$(du -h "$TARBALL" | awk '{print $1}')"
BUNDLE_SIZE="$(du -h "$BUNDLE" | awk '{print $1}')"

echo "------------------------------------------------------------------------"
echo "Built clean offline packages:"
echo "  1. $BUNDLE ($BUNDLE_SIZE)  <-- Drop this 1 file on any server!"
echo "  2. $TARBALL ($TAR_SIZE)"
echo
echo "Deploy on any offline server:"
echo "  bash dotfiles-bundle.sh --self-delete && source ~/.bashrc"
echo "------------------------------------------------------------------------"
