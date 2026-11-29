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
├── install.sh              # Drag-and-drop installer (copy by default, --clean, --symlink, --dry-run)
├── uninstall.sh            # Safe uninstaller (works with copy or symlink installs, --restore)
├── pack.sh                 # Builds 1-file self-extracting dist/dotfiles-bundle.sh & dotfiles.tar.gz
├── GUIDE.md                # Full file-by-file reference & teaching guide
└── README.md
```

---

## Quick Start

### Option A: 1-File Offline Bundle (Best for Air-Gapped Servers)
Build a single ~32 KB self-extracting installer (strictly excludes `.git` and `.moshellrc`):
```bash
./pack.sh
```
Drop `dist/dotfiles-bundle.sh` onto any server and run:
```bash
bash dotfiles-bundle.sh --self-delete && source ~/.bashrc
```
*(Extracts to `/tmp`, backs up existing configs to `~/.dotfiles_backup/`, copies everything into `$HOME`, cleans up `/tmp`, and deletes the bundle file.)*

### Option B: Clone or Drag-and-Drop Folder
```bash
git clone https://github.com/MervanA/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh --dry-run      # Preview actions without making changes
./install.sh                # Copy configs into $HOME & backup existing files
./install.sh --clean        # Copy into $HOME, then delete the dropped folder (refuses if .git exists)
./install.sh --symlink      # Use live symlinks instead of copies (ideal for your main dev machine)

source ~/.bashrc
```

### 3. Uninstall (Optional)
```bash
./uninstall.sh --dry-run    # Preview what will be removed
./uninstall.sh              # Remove installed dotfiles (copy or symlink)
./uninstall.sh --restore    # Remove dotfiles and restore the latest backup
```
*Runtime state (`~/.local/state/`) and `~/.moshellrc` are never touched.*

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
