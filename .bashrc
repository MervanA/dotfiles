#!/usr/bin/env bash
# ==============================================================================
# ~/.bashrc - User Specific Interactive Configuration
# ==============================================================================
# This file is an entrypoint that delegates to the modular XDG configuration.

if [[ -f "${XDG_CONFIG_HOME:-$HOME/.config}/bash/bashrc" ]]; then
    # shellcheck source=/dev/null
    source "${XDG_CONFIG_HOME:-$HOME/.config}/bash/bashrc"
elif [[ -f "$HOME/.config/bash/bashrc" ]]; then
    # shellcheck source=/dev/null
    source "$HOME/.config/bash/bashrc"
fi
