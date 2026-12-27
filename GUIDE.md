# Complete Dotfiles Reference & Teaching Guide

This document explains **every single file** in this repository—what it does, why it is written the way it is, and how to use it effectively. It is written both as a daily reference and as a practical guide for anyone learning how Bash, Readline, Tmux, Vim, and Git work together on Linux, WSL, and offline/air-gapped servers.

---

## Table of Contents

1. [How Everything Connects (Startup Flow)](#1-how-everything-connects-startup-flow)
2. [Copy Mode vs. Symlink Mode](#2-copy-mode-vs-symlink-mode)
3. [Root Files (`install.sh`, `.bash_profile`, `.bashrc`, `.gitignore`)](#3-root-files)
4. [Bash Configuration (`.config/bash/`)](#4-bash-configuration-configbash)
5. [Tmux Configuration (`.config/tmux/tmux.conf`)](#5-tmux-configuration-configtmuxtmuxconf)
6. [Clipboard Bridge (`.local/bin/tmux-copy`)](#6-clipboard-bridge-localbintmux-copy)
7. [Vim Configuration (`.config/vim/vimrc`)](#7-vim-configuration-configvimvimrc)
8. [Git Configuration (`.config/git/`)](#8-git-configuration-configgit)
9. [Color Palette Parity (Bash ↔ Tmux)](#9-color-palette-parity-bash--tmux)
10. [Daily Cheat Sheet](#10-daily-cheat-sheet)

---

## 1. How Everything Connects (Startup Flow)

When you open a terminal or SSH into a server, Bash loads files in a strict order:

```text
SSH / Login Shell
  └── ~/.bash_profile               (delegates to ~/.bashrc)
        └── ~/.bashrc               (delegates to ~/.config/bash/bashrc)
              └── ~/.config/bash/bashrc
                    ├── 1. env.sh          (XDG paths, PATH, EDITOR, LESS, history)
                    ├── 2. keybindings.sh  (dircolors, inputrc, Vi+Emacs keys, Ctrl-Z toggle)
                    ├── 3. aliases.sh      (command shortcuts & safe defaults)
                    ├── 4. functions.sh    (mkcd, extract, ssh, bak, serve, rsync helpers)
                    ├── 5. bookmarks.sh    (unified pure-Bash `bm` bookmarks)
                    ├── 6. tools.sh        (optional hooks: fzf, zoxide, direnv)
                    ├── 7. prompt.sh       (2-line signature PS1 with IP & Git branch)
                    └── 8. ~/.bashrc.local (optional machine-only overrides, untracked)
```

**Why modular files instead of one giant `.bashrc`?**
- **Deterministic order:** `env.sh` always runs before `prompt.sh`, so environment variables are guaranteed to exist when later scripts need them.
- **Easy debugging:** If a prompt or alias misbehaves, you know the exact 50-line file to open.
- **Clean home directory:** Everything lives under `~/.config/` (XDG Base Directory standard) instead of scattering dozens of hidden files in `$HOME`.

---

## 2. Copy Mode vs. Symlink Mode

`install.sh` supports two deployment modes so it works seamlessly on both **offline servers** and your **main development machine**:

- **Default (`./install.sh` — Copy Mode):** Copies all real config files into `$HOME` and backs up existing files to `~/.dotfiles_backup/<timestamp>/`. Once finished, you can **delete the dropped `dotfiles/` folder** (or pass `./install.sh --clean` to delete it automatically) and everything stays 100% self-contained.
- **Dev Box (`./install.sh --symlink` — Symlink Mode):** Creates symbolic links (`~/.config/bash ──► <repo>/.config/bash`) so editing files in the Git repo takes effect immediately without re-running `install.sh`.

In either mode:
- To apply Bash changes in an already-open terminal, run `source ~/.bashrc`.
- To apply Tmux changes in an active Tmux session, press <kbd>Ctrl-a</kbd> then <kbd>r</kbd>.

---

## 3. Root Files

### `install.sh`
A zero-dependency Bash installer built for drag-and-drop server deployment.

- **Copy by default:** Copies `.config/{bash,tmux,vim,git}`, `.bashrc`, `.bash_profile`, `.vimrc`, and `.local/bin/tmux-copy` into `$HOME` and sets `+x` on `tmux-copy` (important when files are uploaded via WinSCP/FAT).
- **Safe backups:** First-ever install backs up the server's pre-dotfiles files to `~/.dotfiles_backup/original/` (never overwritten by future upgrades). Subsequent upgrades back up to `~/.dotfiles_backup/<YYYYMMDD_HHMMSS>/`.
- **Standalone uninstaller:** Installs `uninstall.sh` as `~/.local/bin/dotfiles-uninstall` so you can cleanly uninstall or restore even after deploying with `dotfiles-bundle.sh --self-delete`.
- **Self-cleanup (`--clean` / `-c`):** Copies everything into `$HOME` and then deletes the temporary drop folder. Includes hard safety guards: refuses to delete `$HOME`, `/`, or any folder containing `.git`.
- **Symlink mode (`--symlink` / `-s`):** Creates live symlinks instead of copies (cannot be combined with `--clean`).
- **Self-path guard:** Safely skips items if `src` and `dest` are the same path (prevents circular symlink loops if accidentally run directly inside `$HOME`).
- **Dry-run mode (`--dry-run` / `-n`):** Prints every backup, copy/link, and cleanup action without modifying disk.
- **State directories:** Automatically creates `~/.local/state/bash` and `~/.local/state/vim/{undo,swap,backup}`.

### `uninstall.sh`
A safe uninstaller that cleanly reverses `install.sh` for both **copied** and **symlinked** installations.

- **Safe removal:** Removes deployed config files/directories and symlinks pointing into this repo (unrelated symlinks are marked `[KEEP]` and untouched).
- **Backup restoration (`--restore` / `-r`):** Automatically locates the most recent `~/.dotfiles_backup/<timestamp>/` folder and restores your original files.
- **Dry-run mode (`--dry-run` / `-n`):** Previews every remove and restore action without touching disk.
- **Preserves user data:** Never deletes `~/.local/state/` (history, bookmarks, Vim undo) or `~/.moshellrc`.

### `pack.sh`
Builds clean, offline-ready deployment packages under `dist/` (gitignored) using a strict allow-list so `.git`, `.moshellrc`, and `*.local` can never be bundled:

- **`dist/dotfiles-bundle.sh` (~36 KB):** A single ASCII-safe, self-extracting Bash script (`base64` + `tar.gz`). Supports `--list` (view packaged files without extracting), `--extract-only <dir>` (unpack for inspection), `--dry-run`, and `--self-delete`. Drop this one file onto any offline server and run `bash dotfiles-bundle.sh --self-delete && source ~/.bashrc`.
- **`dist/dotfiles.tar.gz` (~24 KB):** A clean standard gzipped tarball if you prefer manual extraction.

### `.bash_profile`
Read by **login shells** (such as SSH logins or Linux TTY consoles). Its only job is to source `~/.bashrc` so you get the exact same environment whether you log in over SSH or open a local terminal tab.

### `.bashrc`
Read by **interactive non-login shells** (local terminal windows, Tmux panes). It is a thin entrypoint that delegates straight to `~/.config/bash/bashrc`.

### `.gitignore`
Prevents private credentials, local overrides, editor swap files, and backup folders from ever being committed to Git:
- `.moshellrc` (work credentials—never pushed to Git)
- `*.local`, `.env*` (host-specific secrets/settings)
- `.dotfiles_backup/`, `*.swp`, `*.bak`, `.DS_Store`, `Thumbs.db`

---

## 4. Bash Configuration (`.config/bash/`)

### `.config/bash/bashrc`
The central orchestrator for interactive Bash sessions.

- **Non-interactive guard (`[[ $- != *i* ]] && return`):** Critical for remote servers. Tools like `scp`, `rsync`, and SFTP invoke a non-interactive shell; if `.bashrc` prints anything or runs interactive commands during those transfers, `scp`/`rsync` will fail. This single line exits immediately for non-interactive shells.
- **Shell options (`shopt`):**
  - `checkwinsize`: Keeps line wrapping accurate when you resize your terminal window.
  - `histappend`: Appends history instead of overwriting it when multiple terminals close.
  - `cmdhist` & `lithist`: Saves multi-line commands cleanly as one history entry.
  - `histreedit` & `histverify`: Lets you review/fix `!` history expansions before executing them.
  - `globstar`: Enables `**` recursive globbing (e.g., `ls **/*.conf`).
  - `cdspell` & `dirspell`: Auto-corrects minor typos in directory names.
  - `autocd`: Typing `/var/log` + <kbd>Enter</kbd> changes into `/var/log` without typing `cd`.
  - `no_empty_cmd_completion`: Prevents Bash from scanning your entire `$PATH` if you hit <kbd>Tab</kbd> on an empty line.
  - `set -o noclobber`: Blocks accidental file overwrites with `>` (use `>|` when you intentionally want to overwrite).
- **Local overrides:** If `~/.bashrc.local` exists on a specific machine, it is sourced last so you can add host-specific settings without dirtying Git.

### `.config/bash/env.sh`
Defines environment variables and XDG paths.

- **XDG Base Directories:** Sets `XDG_CONFIG_HOME` (`~/.config`), `XDG_DATA_HOME` (`~/.local/share`), `XDG_STATE_HOME` (`~/.local/state`), and `XDG_CACHE_HOME` (`~/.cache`).
- **Deduplicated `PATH`:** Prepends `~/.local/bin` and `~/bin` for highest precedence, and appends `~/.eric/moshell`, `/usr/local/go/bin`, and `$GOPATH/bin` only when those directories exist on the host (prevents `PATH` duplication and avoids clutter on hosts without those tools).
- **Default editors & colored pager:**
  - `EDITOR=vim`, `VISUAL=vim`, `PAGER=less`.
  - `MANROFFOPT="-c"` and a custom `LESS` color string so `man` pages and `less` output have readable syntax coloring without needing external tools.
- **History:** Stores 100,000 timestamped lines (`HISTTIMEFORMAT='%F %T '`) in `~/.local/state/bash/history`, ignores leading-space commands and duplicates (`ignoreboth:erasedups`), and filters noisy commands via `HISTIGNORE`.

### `.config/bash/keybindings.sh`
Configures GNU Readline, terminal colors for `ls`, and hybrid Vi/Emacs editing.

- **Assets:** Loads `.config/bash/assets/dircolors` (via `dircolors`) and `.config/bash/assets/inputrc` (via `bind -f`).
- **Vi mode with visual cursor feedback:**
  - Enables `set -o vi`.
  - Switches your terminal cursor automatically: **vertical beam** (`\e[6 q`) in Insert mode, **solid block** (`\e[2 q`) in Normal/Command mode.
- **Emacs shortcuts kept inside Vi Insert mode:** You keep Vi modal power while retaining fast line-editing muscle memory:
  - <kbd>Ctrl-A</kbd> / <kbd>Ctrl-E</kbd>: Jump to start / end of line.
  - <kbd>Ctrl-U</kbd> / <kbd>Ctrl-K</kbd>: Delete to start / end of line.
  - <kbd>Ctrl-W</kbd>: Delete previous word.
  - <kbd>Ctrl-L</kbd>: Clear screen.
  - <kbd>Ctrl-R</kbd>: Reverse incremental history search.
- **Prefix history search:** <kbd>↑</kbd> / <kbd>↓</kbd> search only history entries starting with what you have already typed.
- **Space expansions:** `magic-space` expands history tokens like `!!` when you press Space; <kbd>Ctrl-Space</kbd> runs `shell-expand-line`.
- **<kbd>Ctrl-Z</kbd> Vim ⇄ Shell Toggle:** Press <kbd>Ctrl-Z</kbd> inside Vim to suspend it to the shell; press <kbd>Ctrl-Z</kbd> on an empty Bash prompt to bring Vim right back to the foreground.

### `.config/bash/aliases.sh`
Command shortcuts designed for safety and muscle memory.

- **Safe file operations:** `cp -riv`, `mv -iv`, `rm -riv`, `mkdir -vp` (prompts before overwriting/deleting and shows what happened; bypass with `\rm -f` when needed).
- **Directory listing (`als` base):**
  - `als`: Long ISO timestamps, classified file markers (`/` for dirs, `*` for executables), colored output.
  - `lX` (sort by extension), `lS` (sort by size, largest at bottom), `lR` (recursive), `lt` (sort by modified time, newest at bottom), `lD` (directories only).
- **Quick permissions:** `600`, `644`, `700`, `711`, `755`, `777` (all run `chmod -v`).
- **System & archives:** `cls`, `dt` (`tree -ch`), `hi` (`history | grep -i`), `ps` (`ps faxu` process tree), `ping -c 4`, `wget -c`, `mktar`, `mkxz`, `mkgz`, `path` (prints `$PATH` one directory per line).
- **Tmux shortcuts:** `t` (attach or start new session), `ts` (list sessions), `tn <name>` (create named session).
- **Git shortcuts:** `g`, `gs`, `ga`, `gaa`, `gc`, `gcm`, `gco`, `gcb`, `gd`, `gds`, `gp`, `gpl`, `gl` (compact colorized commit graph).
- **Progressive extras:** If `eza`, `bat`, or `rg` happen to be installed, adds `ez`, `bat`, and `rgi` without breaking standard commands.

### `.config/bash/functions.sh`
Portable Bash functions that work on offline servers without extra dependencies:

- `mkcd <dir>` — Creates a directory (including parents) and `cd`s into it.
- `extract <archive>` — Universal extractor supporting `.tar.gz`, `.tar.bz2`, `.tar.xz`, `.tar.zst`, `.zip`, `.7z`, `.rar`, `.gz`, `.bz2`, `.xz`.
- `ports` — Lists listening TCP/UDP ports using `ss`, falling back to `netstat` or `lsof`.
- `myip [-p|--public]` — Prints local interface IPs cleanly; pass `-p` to also query public IP.
- `vman <cmd>` — Opens any `man` page inside Vim (searchable, scrollable with Vi keys).
- `refresh` — Auto-detects `apt`, `dnf`, `pacman`, `apk`, or `brew` and runs update + cleanup.
- `ssh ...` — **Auto-naming Tmux wrapper:** When running `ssh [flags] user@host [cmd]` inside Tmux, accurately extracts `host`, renames the current Tmux window tab, and restores the previous window name on exit.
- `twork <layout> [session]` — **Zero-plugin Tmux workspace launcher:** Built-in `dev`, `ops`, and `monitor` layouts with Tab completion, plus automatic discovery of custom per-server layouts in `~/.config/dotfiles-local/tmux/layouts/<name>.sh`.
- `bak <path>` — Creates an instant timestamped backup (`file.bak.YYYYMMDD_HHMMSS`).
- `serve [port]` — Starts a quick HTTP file server on the current directory (tries `python3`, `python`, `busybox`, `ruby`).
- **Rsync fleet tools:**
  - `sync-to <local_path> <host> [remote_dest]` — Pushes files/dirs via `rsync -avzP --human-readable`.
  - `sync-from <host> <remote_path> [local_dest]` — Pulls files/dirs from a remote host.
  - `sync-cluster <local_path> <remote_dest> <host1> <host2>...` — Broadcasts a file/dir across multiple servers in one command.
- **Host tab-completion:** Automatically completes hostnames from `~/.ssh/config` and `~/.ssh/known_hosts` for `ssh`, `sync-to`, and `sync-from`.

### `.config/bash/bookmarks.sh`
A unified, pure-Bash directory bookmarking command (`bm`) with zero external dependencies. Saves bookmarks to `~/.local/state/bash/bookmarks`.

- `bm` — Lists all saved bookmarks in a formatted table.
- `bm <name>` — Jumps straight to the bookmarked directory.
- `bm add [dir|name] [name]` — Bookmarks `$PWD` or `<dir>` (deduplicates automatically).
- `bm rm <name>` — Deletes a bookmark.
- `bm clear` — Clears all bookmarks.
- Includes context-aware **Tab completion** for bookmark names, subcommands, and directories (`bm add <Tab>`).

### `.config/bash/tools.sh`
**Progressive enhancement layer.** Checks if optional modern CLI tools are installed and silently skips them if absent (zero errors on minimal/offline servers):
- `fzf` — Enables fuzzy <kbd>Ctrl-R</kbd> history, <kbd>Ctrl-T</kbd> file search, <kbd>Alt-C</kbd> directory jump (uses `fd` or `rg` as backend if present).
- `zoxide` — Enables smart `z` directory jumping.
- `direnv` — Enables per-directory `.envrc` loading.
- `starship` — Opt-in only if you set `USE_STARSHIP=1` in `~/.bashrc.local`.

### `.config/bash/prompt.sh`
Builds the classic two-line prompt via safely chained `PROMPT_COMMAND`:

```text
┌[(venv) ~/.../dotfiles (main+*? ↑1) | 10.255.255.254 | merva]
└[&1 ✗1 $ 
```

*(When idle/clean with no venv, jobs, or error, it renders identically to the classic `┌[path (branch) | IP | user]` / `└[$ ` layout.)*

- **Why `\[` and `\]` around colors?** Bash needs to know which characters are invisible ANSI escape codes. Without `\[...\]`, Bash miscalculates line width and wraps long commands over the start of the same line.
- **Native Path Truncation:** Sets `PROMPT_DIRTRIM=3` (configurable via `PROMPT_DIRTRIM` in `~/.bashrc.local`) so deep paths shorten to `~/.../a/b/c` with zero subshells.
- **Zero-Overhead Contextual Indicators:**
  - **Non-zero exit code:** Captured first in `_build_prompt`; displays `✗N` on Line 2 and turns `$` red only when the last command failed.
  - **Root awareness:** Highlights `\u` in red when `EUID == 0`, blue otherwise.
  - **Python venv / Conda:** Disables default PS1 mangling (`VIRTUAL_ENV_DISABLE_PROMPT=1`, `CONDA_CHANGEPS1=false`) and renders `(env)` in cyan at the start of Line 1.
  - **Background jobs:** Shows `&N` on Line 2 only when background jobs are active.
- **Enhanced Git Status (`_get_git_info`):** Single `GIT_OPTIONAL_LOCKS=0 git status --porcelain=v1 -b` call showing branch (or `@short-sha` on detached HEAD), staged (`+`), unstaged (`*`), untracked (`?`), and ahead/behind (`↑n↓m`). Set `DOTFILES_GIT_NO_DIRTY=1` or `git config --bool bash.hideDirty true` for fast branch-only mode on huge/NFS repos.
- **Dynamic IPv4 (`_get_ip_address` & `prompt-refresh-ip`):** Prefers primary outbound IPv4 via `ip -4 route get`, falls back to `hostname -I` (filtering out IPv6, loopback, link-local, and Docker bridges) and `ip -4 addr`. Cached once per session; run `prompt-refresh-ip` to re-query (e.g., after VPN changes) or set `DOTFILES_PROMPT_IP` to override statically.
- **Safe `PROMPT_COMMAND` Chaining:** Supports both Bash 5.1+ array and legacy string `PROMPT_COMMAND`, prepending `_build_prompt` (so `$?` is captured before `zoxide`/`direnv` run), appending `history -a`, and automatically stepping aside when `USE_STARSHIP=1` is enabled.

### `.config/bash/assets/dircolors` & `info_dircolors.md`
Defines `LS_COLORS` for `ls` and GNU Readline (`colored-stats` Tab completion). Tuned specifically for dark terminals to eliminate common readability bugs:
- Directories are **bold cyan** (`01;36`) instead of unreadable dark blue on black.
- Executables are **bold green** (`01;32`).
- Sticky / world-writable (`777`) directories (common on WSL `/mnt/c` and `/tmp`) use **underlined cyan/yellow** (`01;36;04`, `01;33;04`) instead of blinding blue-on-green background blocks. `keybindings.sh` also strips any legacy `ow=`/`tw=`/`st=` entries from `LS_COLORS` and re-toggles Readline's `colored-stats` so `cd <Tab>` completion always picks up the clean colors.
- `info_dircolors.md` is a quick reference for ANSI color codes if you ever want to customize it further.

### `.config/bash/assets/inputrc`
GNU Readline configuration applied to Bash (and any other Readline-based CLI):
- `completion-ignore-case on`: Tab-completion ignores uppercase/lowercase.
- `colored-stats on` & `visible-stats on`: Tab-completion results use `LS_COLORS` and append `/` to directories.
- `show-all-if-ambiguous on`: Lists matches on the **first** <kbd>Tab</kbd> press instead of requiring a double-tap.
- `mark-symlinked-directories on` & `skip-completed-text on`: Appends `/` to symlinked directories and avoids duplicating text when completing mid-word.

---

## 5. Tmux Configuration (`.config/tmux/tmux.conf`)

Designed for low latency, true color accuracy, and zero external plugins.

### Core Ergonomics
- **Prefix:** Changed from `Ctrl-b` to <kbd>Ctrl-a</kbd>. Double-tapping <kbd>Ctrl-a</kbd> switches to the last active window.
- **Vim-friendly timing:** `escape-time 10` eliminates the sluggish delay when pressing <kbd>Esc</kbd> in Vim; `focus-events on` lets Vim detect pane focus changes.
- **TrueColor pass-through:** `default-terminal "tmux-256color"` + `terminal-features ",*:RGB"` + `terminal-overrides ",*256col*:Tc,xterm*:Tc,alacritty:Tc"` guarantees 24-bit colors match raw Bash.
- **Indexing:** Windows and panes start at `1` (matching physical keyboard layout `1–9`) and automatically renumber when closed.
- **History & Mouse:** 32,768-line scrollback buffer and full mouse support.

### Status Bar & Borders
- Top-mounted, transparent (`bg=default`) status bar harmonized with the Bash PS1 color palette:
  - **Left:** `[session_name]` in yellow brackets with blue session name.
  - **Center/Tabs:** Active tab in yellow `[#I:#W]`, inactive tabs in gray (`colour244`).
  - **Right:** Red dynamic IP, yellow date/time, green timezone.
  - **Pane Borders:** Simple lines—`yellow` for active pane, `colour244` for inactive panes.

### Keybindings
- **Splits & Windows (preserve current directory):** `|` horizontal split, `_` vertical split, `c` new window.
- **Pane navigation & resizing:** `h/j/k/l` to move between panes; `Ctrl-h/j/k/l` to resize by 6 cells.
- **Pane layout tools:** `b` breaks current pane into its own window; `J` joins a pane from another window; `<` / `>` swaps pane order.
- **Sessions (zero tools):** `s` or `Ctrl-s` opens the interactive visual session tree; `Ctrl-c` prompts to create a named session; `R` renames current session; `(` / `)` cycles sessions.
- **Nested Tmux:** Pressing <kbd>Ctrl-a</kbd> then <kbd>a</kbd> sends the prefix to an inner/remote Tmux session over SSH.
- **Power tools:** `y` toggles `synchronize-panes` (type into all panes at once); `S` prompts to SSH in a new named window; `M` opens a man page in a new window; `p` logs the entire scrollback buffer to `~/tmux-session.log`; `r` reloads config.

### Zero-Jump Copy & Paste
- `set-clipboard on` enables **OSC 52** (copies directly to your host OS clipboard even across SSH).
- **No more snapping to the bottom:**
  - Dragging with the mouse (`MouseDragEnd1Pane`) and pressing `y` both use `copy-pipe-no-clear "~/.local/bin/tmux-copy"`—copying text while keeping your exact scroll position.
  - Single-clicking inside copy mode clears the highlight without exiting copy mode.
  - Double-click copies a word; triple-click copies a line—both stay in place.
  - Press `Enter` to copy-and-exit, or `q` / <kbd>Esc</kbd> to exit when ready.

---

## 6. Clipboard Bridge (`.local/bin/tmux-copy`)

A tiny, portable POSIX shell script that routes standard input to whichever OS clipboard tool exists on the machine:
1. `clip.exe` (WSL → Windows clipboard)
2. `wl-copy` (Linux Wayland)
3. `xclip` (Linux X11)
4. `pbcopy` (macOS)
5. Fallback: silently discards stdin so Tmux's native **OSC 52** escape sequence handles remote SSH terminals cleanly without errors.

---

## 7. Vim Configuration (`.config/vim/vimrc`)

100% pure Vimscript for **stock Vim 8/9**—zero plugins, zero network calls, <5ms startup.

- **Display & Navigation:**
  - `number relativenumber`: Hybrid line numbers (absolute on current line, relative above/below for fast `5j`/`12k` jumps).
  - `scrolloff=8`: Keeps 8 lines of context visible when scrolling.
  - `cursorline`, `termguicolors`, beam/block terminal cursor switching, and clean `listchars` for trailing spaces/tabs.
- **Search & Indentation:** 4-space soft tabs (`expandtab`), `ignorecase` + `smartcase`, `incsearch`, `hlsearch`.
- **XDG State & Persistent Undo:** Stores `undo`, `swap`, and `backup` files under `~/.local/state/vim/` so your undo history survives closing and reopening files.
- **Zero-Plugin Statusline:** Pure Vimscript statusline showing current mode (`NORMAL`/`INSERT`/`VISUAL`), file path/flags, filetype, line-ending format (`unix`/`dos`), encoding, percentage, and `line:column`.
- **Seamless Clipboard Sync (`TextYankPost`):** Whenever you yank (`y`) in Vim, it automatically pushes the text to both the Tmux buffer (`tmux set-buffer`) and your host OS clipboard (`~/.local/bin/tmux-copy`).
- **Leader (<kbd>Space</kbd>) & Key Mappings:**
  - `<leader>w` save, `<leader>q` quit, `<leader>h` clear search highlight.
  - `<leader>p` / `<leader>P` paste from Tmux buffer below/above cursor.
  - `<leader>bn` / `<leader>bp` / `<leader>bd` buffer next/prev/delete.
  - `<leader>t` open built-in Vim terminal (<kbd>Esc</kbd> exits terminal mode).
  - <kbd>Ctrl-h/j/k/l</kbd> switch Vim splits directly.
  - Visual `<` / `>` re-selects after indenting; Visual `J` / `K` moves selected lines up/down.
- **Power Helpers:**
  - `<leader>bg` — Toggles cleanly between `midnight-oasis` (dark, default) and `burning-daylight` (light).
  - **Large-File Mode (>10 MB):** Automatically disables syntax highlighting, swapfile, persistent undo, cursorline, relativenumber, and yank-sync when opening huge server logs.
  - `:w!!` — Writes the file via `sudo tee` if you forgot to launch Vim with `sudo`.
  - `:DiffOrig` — Opens a vertical side-by-side diff comparing your unsaved edits against the file on disk.
  - Auto-restore cursor position — Reopens files at the exact line where you left off.
  - **Local overrides:** Automatically loads `~/.config/dotfiles-local/vimrc` and `~/.config/dotfiles-local/vim/<hostname>.vim` if present.

---

## 8. Git Configuration (`.config/git/`)

### `.config/git/config`
Modern, safe defaults that work on any Git 2.28+ installation:
- `init.defaultBranch = main`: New repos default to `main`.
- `pull.rebase = true` & `rebase.autoStash = true`: Keeps history linear and automatically stashes/restores dirty working changes on pull.
- `push.autoSetupRemote = true`: Pushing a brand-new branch automatically sets upstream tracking—no more `git push --set-upstream origin ...`.
- `diff.algorithm = histogram` & `diff.colorMoved = default`: Cleaner, smarter diffs that highlight moved code blocks.
- `merge.conflictstyle = zdiff3`: Shows the common ancestor alongside both sides during merge conflicts.
- `rerere.enabled = true`: Remembers how you resolved a merge conflict so you never solve the same conflict twice.
- **Built-in Git aliases:** `git st`, `git co`, `git cb`, `git ci`, `git ca`, `git can` (amend no-edit), `git br`, `git df`, `git dfs`, `git lg`, `git lga`, `git last`, `git unstage`, `git discard`, `git aliases`.

### `.config/git/ignore`
Global ignore rules applied to every repository on the machine (compiled binaries, editor swap files, OS metadata like `.DS_Store` / `Thumbs.db`, IDE folders, and `*.local` / `.moshellrc` secrets).

---

## 9. Color Palette Parity (Bash ↔ Tmux)

Both Bash (`prompt.sh`) and Tmux (`tmux.conf`) are locked to the **exact same ANSI color indices** (no mismatched bold vs. normal shades):

| Role | Bash ANSI Sequence | Tmux Style | Color Index |
| :--- | :--- | :--- | :--- |
| Frame & Active Border | `\033[33m` | `fg=yellow` | Index 3 |
| Separators & Inactive Border | `\033[38;5;244m` | `fg=colour244` | Index 244 |
| Working Dir & Timezone | `\033[32m` | `fg=green` | Index 2 |
| Dynamic IP Address | `\033[31m` | `fg=red` | Index 1 |
| Username & Session Name | `\033[34m` | `fg=blue` | Index 4 |

---

## 10. Daily Cheat Sheet

| Goal | Command / Shortcut |
| :--- | :--- |
| Bookmark current dir or path | `bm add [dir\|name] [name]` |
| Jump to bookmarked directory | `bm <name>` (with `<Tab>` completion) |
| List / remove / clear bookmarks | `bm` / `bm rm <name>` / `bm clear` |
| Instant timestamped file backup | `bak <file>` |
| Sync file to a server | `sync-to <file> <host> [dest]` |
| Pull file from a server | `sync-from <host> <path> [dest]` |
| Broadcast file to multiple servers | `sync-cluster <file> <dest> <h1 h2 ...>` |
| Toggle Vim ⇄ Shell | <kbd>Ctrl-Z</kbd> |
| Attach/create Tmux session | `t` / `tn <name>` / `ts` |
| Launch Tmux workspace layout | `twork <dev\|ops\|monitor> [name]` |
| Tmux interactive session picker | <kbd>Ctrl-a</kbd> then <kbd>s</kbd> |
| Tmux copy without jumping to bottom | Drag mouse or `v` + `y` |
| Tmux send prefix to nested SSH Tmux | <kbd>Ctrl-a</kbd> then <kbd>a</kbd> |
| Tmux broadcast typing to all panes | <kbd>Ctrl-a</kbd> then <kbd>y</kbd> |
| Vim toggle dark/light theme | <kbd>Space</kbd> then `bg` |
| Vim save with sudo (forgot `sudo`) | `:w!!` |
| Vim diff unsaved buffer vs disk | `:DiffOrig` |
| Vim paste from Tmux buffer | <kbd>Space</kbd> then `p` |
| Uninstall & restore original configs | `dotfiles-uninstall --restore` |
