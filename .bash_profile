#!/usr/bin/env bash
# ==============================================================================
# ~/.bash_profile - Login Shell Bootstrap
# ==============================================================================

# Ensure ~/.bashrc is loaded for login shells
if [[ -f "$HOME/.bashrc" ]]; then
    # shellcheck source=/dev/null
    source "$HOME/.bashrc"
fi
