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
│   │   ├── bookmarks.sh    # Unified pure-Bash directory bookmarking (bm)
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
Build a single self-extracting installer (strictly excludes `.git` and `.moshellrc`):
```bash
./pack.sh
```
Drop `dist/dotfiles-bundle.sh` onto any server:
```bash
bash dotfiles-bundle.sh --list                     # Inspect bundled files (no changes)
bash dotfiles-bundle.sh --extract-only ./inspect   # Unpack raw files to audit first
bash dotfiles-bundle.sh --self-delete && source ~/.bashrc
```
*(Extracts to `/tmp`, preserves your first pre-dotfiles configs in `~/.dotfiles_backup/original/`, copies everything into `$HOME`, installs `~/.local/bin/dotfiles-uninstall`, cleans up `/tmp`, and deletes the bundle file.)*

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
Works from any server even after `--self-delete`:
```bash
dotfiles-uninstall --dry-run    # Preview what will be removed
dotfiles-uninstall              # Remove installed dotfiles (copy or symlink)
dotfiles-uninstall --restore    # Remove dotfiles and restore ~/.dotfiles_backup/original/
```
*Runtime state (`~/.local/state/`), local overrides (`~/.config/dotfiles-local/`), and `~/.moshellrc` are never touched.*

---

## Highlights

- **Signature 2-Line Bash Prompt:** `┌[(venv) path (branch+*? ↑n↓m) | IP | user]` / `└[&2 ✗1 $ ` harmonized bit-for-bit with Tmux colors—with `PROMPT_DIRTRIM=3`, zero-overhead contextual indicators (venv/conda, background jobs, non-zero exit status, root-in-red), NFS/legacy-Git-safe status, cached IPv4 resolution (`prompt-refresh-ip`, `DOTFILES_PROMPT_IP`), and safe `PROMPT_COMMAND` chaining (`zoxide`, `direnv`, `starship`, `history -a`).
- **Hybrid Vi + Emacs Editing:** Vi mode with cursor shape switching, Emacs shortcuts in insert mode (`Ctrl-A/E/K/U/W/L/R`), prefix history search on `↑`/`↓`, `autocd`, and instant `Ctrl-Z` Vim ⇄ Shell toggling.
- **Unified `bm` Bookmarks, `twork` & Rsync Fleet Sync:** `bm` (`bm add`, `bm <name>`, `bm rm`, `bm clear`), zero-plugin `twork <dev|ops|monitor>` Tmux layout launcher, `sync-to`/`sync-from`/`sync-cluster`, `bak`, and auto-naming `ssh` windows inside Tmux.
- **Zero-Jump Tmux Copy & Paste (Tmux 2.x & 3.x):** Mouse drag, single-click, double-click, triple-click, and `y` copy to Tmux + host OS clipboard (OSC 52 + `tmux-copy`) without snapping back to the bottom prompt.
- **Stock Vim 7.4/8/9 Power Setup:** Bundled `midnight-oasis` (default) & `burning-daylight` themes with `<leader>bg` toggle, >10 MB large-file mode, hybrid line numbers, XDG persistent undo, pure-Vimscript statusline, automatic Vim → Tmux/OS yank sync, `<leader>p` Tmux paste, `:w!!` sudo save, `:DiffOrig`, and auto-restore cursor position.

---

## Local & Per-Server Overrides

Keep host-specific settings and credentials out of Git (never touched by upgrades, `--symlink`, or `dotfiles-uninstall`):
- **Bash:** `~/.bashrc.local`, `~/.config/dotfiles-local/bash/local.sh`, or `~/.config/dotfiles-local/bash/<hostname>.sh`
- **Tmux:** `~/.config/dotfiles-local/tmux.conf`, `~/.config/dotfiles-local/tmux/<hostname>.conf`, and custom `twork` layouts in `~/.config/dotfiles-local/tmux/layouts/<name>.sh`
- **Vim:** `~/.config/dotfiles-local/vimrc` or `~/.config/dotfiles-local/vim/<hostname>.vim`
- **Moshell:** If `~/.eric/moshell` exists on the machine, it is automatically added to `$PATH` by `.config/bash/env.sh`. Keep `.moshellrc` (credentials) directly in `$HOME` (`chmod 600 ~/.moshellrc`); it is gitignored and read natively by `moshell`.
