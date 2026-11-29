# Modern & Extremely Portable Dotfiles

A zero-dependency, modular, and fast dotfiles setup built for Linux servers, offline/air-gapped environments, containers, and WSL.

> **New here or looking for a full file-by-file breakdown?** Read the **[Complete Reference & Teaching Guide (GUIDE.md)](GUIDE.md)**—it explains every single file, why it exists, and how Bash, Readline, Tmux, Vim, and Git work together.

---

## Philosophy

- **Zero-Dependency Core:** Works immediately on vanilla Bash, stock Vim 8/9, and standard Tmux—no plugin managers, no internet downloads, no runtime bloat.
- **Progressive Enhancement:** Automatically hooks into modern CLI tools (`fzf`, `zoxide`, `bat`, `eza`, `ripgrep`, `direnv`) if present, and stays completely silent if absent.
- **XDG Compliant:** Configs live in `~/.config/`, runtime state (history, bookmarks, Vim undo) in `~/.local/state/`, and helpers in `~/.local/bin/`.
- **Unified Visual Palette:** Bash PS1, Tmux status bar, and Tmux pane borders share the exact same ANSI color indices (`yellow`, `colour244`, `green`, `red`, `blue`) with TrueColor pass-through.

---

## Repository Structure

```text
dotfiles/
├── .config/
│   ├── bash/
│   │   ├── bashrc          # Main interactive shell entrypoint & shopt defaults
│   │   ├── env.sh          # XDG paths, deduplicated PATH, colored LESS, 100k history
│   │   ├── keybindings.sh  # Vi mode (beam/block cursor) + Emacs insert keys + Ctrl-Z toggle
│   │   ├── aliases.sh      # Safe defaults, als variants, permissions, Git & Tmux shortcuts
│   │   ├── functions.sh    # mkcd, extract, ports, myip, ssh auto-name, bak, serve, rsync sync
│   │   ├── bookmarks.sh    # Pure-Bash directory bookmarking (mark/jump/marks/unmark)
│   │   ├── tools.sh        # Progressive hooks for fzf, zoxide, direnv
│   │   ├── prompt.sh       # Classic 2-line signature prompt with dynamic IP & Git branch
│   │   └── assets/
│   │       ├── dircolors   # High-contrast LS_COLORS for dark terminals
│   │       ├── inputrc     # GNU Readline completion & display settings
│   │       └── info_dircolors.md
│   ├── git/
│   │   ├── config          # Modern defaults (main, rebase, autoSetupRemote, histogram diff)
│   │   └── ignore          # Global gitignore patterns
│   ├── tmux/
│   │   └── tmux.conf       # Ctrl-a prefix, zero-jump copy/paste, session & pane management
│   └── vim/
│       └── vimrc           # Pure Vimscript stock Vim 8/9 config with clipboard sync & statusline
├── .local/
│   └── bin/
│       └── tmux-copy       # Multi-platform clipboard sink (WSL, Wayland, X11, macOS, OSC 52)
├── .bashrc                 # Root entrypoint delegating to .config/bash/bashrc
├── .bash_profile           # Login shell bootstrap
├── install.sh              # Idempotent symlink installer with --dry-run & automatic backups
├── uninstall.sh            # Safe symlink uninstaller with --dry-run & --restore
├── GUIDE.md                # Full file-by-file reference & teaching guide
└── README.md
```

---

## Quick Start

### 1. Clone the repository
```bash
git clone https://github.com/MervanA/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

### 2. Preview symlinks (Dry Run)
```bash
./install.sh --dry-run
```

### 3. Install & Activate
```bash
./install.sh
source ~/.bashrc
```
*Any existing conflicting files are automatically backed up to `~/.dotfiles_backup/<timestamp>/`. Because `install.sh` creates symlinks, future edits to this repo take effect immediately.*

### 4. Uninstall (Optional)
```bash
./uninstall.sh --dry-run    # Preview what will be unlinked
./uninstall.sh              # Remove symlinks pointing to this repo
./uninstall.sh --restore    # Remove symlinks and restore the latest backup
```
*Only symlinks belonging to this repo are removed; runtime state (`~/.local/state/`) and `~/.moshellrc` are never touched.*

---

## Highlights

- **Signature 2-Line Bash Prompt:** `┌[path (branch*) | dynamic-ip | user]` / `└[$ ` harmonized bit-for-bit with Tmux colors.
- **Hybrid Vi + Emacs Editing:** Vi mode with cursor shape switching, Emacs shortcuts in insert mode (`Ctrl-A/E/K/U/W/L/R`), prefix history search on `↑`/`↓`, `autocd`, and instant `Ctrl-Z` Vim ⇄ Shell toggling.
- **Pure-Bash Bookmarks & Rsync Fleet Sync:** `mark`/`j`/`marks`/`unmark` with tab completion, plus `sync-to`, `sync-from`, `sync-cluster`, `bak`, and auto-naming `ssh` windows inside Tmux.
- **Zero-Jump Tmux Copy & Paste:** Mouse drag, single-click, double-click, triple-click, and `y` copy to Tmux + host OS clipboard (OSC 52 + `tmux-copy`) without snapping back to the bottom prompt.
- **Stock Vim 8/9 Power Setup:** Hybrid line numbers, XDG persistent undo, pure-Vimscript statusline, automatic Vim → Tmux/OS yank sync, `<leader>p` Tmux paste, `:w!!` sudo save, `:DiffOrig`, and auto-restore cursor position.

---

## Local Machine Overrides

Keep host-specific settings and credentials out of Git:
- **Bash overrides:** Create `~/.bashrc.local` (sourced automatically if present).
- **Moshell:** If `~/.eric/moshell` exists on the machine, it is automatically added to `$PATH` by `.config/bash/env.sh`. Keep `.moshellrc` (credentials) directly in `$HOME` (`chmod 600 ~/.moshellrc`); it is gitignored and read natively by `moshell`.
