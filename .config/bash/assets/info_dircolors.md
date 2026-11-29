# DIRCOLORS

## File Types and Codes

| Code | Type | Description |
| :--- | :--- | :--- |
| `no` | NORMAL / NORM | Normal (non-filename) text. Global default. Regular data files that do not possess any special characteristics or permissions. |
| `fi` | FILE | Normal file. Similar to NORMAL, often used interchangeably. |
| `di` | DIR | Directory. Containers that can hold other files and directories. |
| `ln` | LINK / SYMLINK / LNK | Symbolic link. Pointers to other files or directories. If set to 'target', the color is as for the file pointed to. |
| `or` | ORPHAN | Orphaned symbolic link pointing to a non-existent file. |
| `mi` | MISSING | Missing file or directory pointed to by a symbolic link (visible with `ls -l`). |
| `pi` | FIFO / PIPE | Named pipe (FIFO file) used for interprocess communication. |
| `so` | SOCK | Socket file used for interprocess communication between different processes. |
| `bd` | BLK / BLOCK | Block device (buffered) special file (e.g., hard drives or SSDs). |
| `cd` | CHR / CHAR | Character device (unbuffered) special file (e.g., terminals or serial ports). |
| `ex` | EXEC | Executable file (has `x` set in permissions). Can be run as programs or scripts. |
| `do` | DOOR | Door files. Special files used for interprocess communication on some systems. |
| `su` | SETUID | File that is setuid (`u+s`). Allows execution with the permissions of the file owner. |
| `sg` | SETGID | File that is setgid (`g+s`). Allows execution with the permissions of the file's group. |
| `tw` | STICKY_OTHER_WRITABLE | Directory that is sticky and other-writable (`+t, o+w`). |
| `ow` | OTHER_WRITABLE | Directory that is other-writable (`o+w`) and not sticky. |
| `st` | STICKY | Directory with the sticky bit set (`+t`) and not other-writable. Ensures only owner can delete/rename files. |
| `*.ext` | `*.extension` | Every file using this extension (e.g., `*.rpm` = files with the ending `.rpm`). |
| - | RESET | Attribute used to reset the color and text attributes to their default values. |
| - | MULTIHARDLINK | Files with multiple hard links (multiple names that point to the same underlying disk file). |
| - | CAPABILITY | Files with POSIX capabilities (permissions beyond traditional user/group/other permissions). |

---

## ANSI Escape Codes

*ANSI escape codes (ISO 6429) color sequences. The most common codes are:*

### Escape Characters

| Code | Name |
| :--- | :--- |
| **0** | Reset |
| **1** | Bold |
| **2** | Dim |
| **3** | Italic |
| **4** | Underline |
| **5** | Slow blink |
| **6** | Rapid blink |
| **7** | Reverse |
| **8** | Hide |
| **9** | Strike through |
| **10** | Primary font |
| **11–19** | Alternative font |
| **30–37** | Set foreground color |
| **38** | Set foreground color |
| **39** | Default foreground color |
| **40–47** | Set background color |
| **48** | Set background color |
| **49** | Default background color |
| **51** | Framed |
| **52** | Encircled |
| **53** | Overlined |

### Colors

| FG | BG | Name |
| :--- | :--- | :--- |
| **30** | **40** | Black |
| **31** | **41** | Red |
| **32** | **42** | Green |
| **33** | **43** | Yellow |
| **34** | **44** | Blue |
| **35** | **45** | Magenta |
| **36** | **46** | Cyan |
| **37** | **47** | White |
| **90** | **100** | Bright Black (Gray) |
| **91** | **101** | Bright Red |
| **92** | **102** | Bright Green |
| **93** | **103** | Bright Yellow |
| **94** | **104** | Bright Blue |
| **95** | **105** | Bright Magenta |
| **96** | **106** | Bright Cyan |
| **97** | **107** | Bright White |

---

## How to Configure Settings

### 8-bit Colors

```sh
Select foreground color: 38;5;n
Select background color: 48;5;n
```

### 24-bit Colors

```sh
Select foreground color: 38;2;r;g;b
Select background color: 48;2;r;g;b
```

### Examples

```sh
.mp3  38;5;160                   # Set foreground color to 160
.flac 48;5;240                   # Set background color to 240
.ogg  38;5;160;48;5;240          # Set foreground color 160 *and* background color 240
.wav  01;04;05;38;5;160;48;5;240 # Bold (01), underlined (04), blink (05), fg 160, bg 240
```
