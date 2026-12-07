# dotfiles

Personal configs, one folder per app.

| Folder | App | Platform |
|---|---|---|
| `wezterm/` | [WezTerm](https://wezterm.org) terminal | Windows |
| `nushell/` | [Nushell](https://www.nushell.sh) shell | Windows |
| `starship/` | [Starship](https://starship.rs) prompt (used by Nushell) | any |
| `nvim/` | Neovim | any |
| `kitty/`, `picom/`, `nitrogen/` | Linux desktop | Linux |
| `lazygit/`, `neovide/` | Git TUI, Neovim GUI | any |

## Windows terminal setup

WezTerm + Nushell + Starship, Tokyo Night colours throughout.

### 1. Install

```powershell
winget install wez.wezterm Nushell.Nushell Microsoft.PowerShell Starship.Starship ajeetdsouza.zoxide rsteube.Carapace
winget install junegunn.fzf BurntSushi.ripgrep.MSVC
```

Font: **JetBrainsMono Nerd Font** (https://www.nerdfonts.com).

### 2. Point each app at this repo

The live config files are one-line loaders, so editing the repo *is* editing
the setup (WezTerm reloads on save).

`~/.wezterm.lua`:

```lua
local wezterm = require 'wezterm'
local path = [[D:\Projects\dotfiles\wezterm\wezterm.lua]]
wezterm.add_to_config_reload_watch_list(path)
return dofile(path)
```

Nushell's `config.nu` (find it with `nu -c '$nu.config-path'`):

```nu
source D:/Projects/dotfiles/nushell/config.nu
```

Starship needs nothing: `nushell/config.nu` sets `STARSHIP_CONFIG` to
`starship/starship.toml` relative to itself.

### 3. Generate the shell hooks (once per machine, and after upgrades)

```nu
let autoload = ($nu.data-dir | path join vendor autoload)
mkdir $autoload
starship init nu | save -f ($autoload | path join starship.nu)
zoxide init nushell | save -f ($autoload | path join zoxide.nu)
carapace _carapace nushell | save -f ($autoload | path join carapace.nu)
```

### Machine-specific paths

`wezterm/wezterm.lua` hardcodes a few paths for this PC: the Nushell exe, the
yomu reader, Git Bash and `D:\Projects` for the project launcher. Adjust them
at the top of each section on another machine.

### Keys (WezTerm)

| Keys | Does |
|---|---|
| `ALT + \` / `ALT + -` | split side by side / top-bottom |
| `ALT + h j k l` | move between panes |
| `ALT + SHIFT + H J K L` | resize pane |
| `ALT + =` / `ALT + x` | zoom / close pane |
| `ALT + 1…9` | jump to tab |
| `ALT + o` | frosted glass on/off |
| `ALT + SHIFT + P` / `S` | open project as a tab / switch workspace |
| `ALT + SHIFT + W` | PowerShell 7 tab |

**Tabs survive restarts.** About once a minute every tab's splits, split sizes
and folders are saved
([resurrect.wezterm](https://github.com/MLFlexer/resurrect.wezterm), fetched
automatically). Starting WezTerm brings all the tabs back; Claude panes start
`claude --continue`. `ALT + SHIFT + P` opens a project as a tab named after it
(or jumps to it), and a project tab you closed comes back with its own splits.
Saved files are in `%APPDATA%\wezterm\plugins\…resurrect…\state\`
(`workspace\default.json` = all tabs, `tab\<project>.json` = one project);
delete a project's file to get the default Claude + shell layout back.

ALT+R and ALT+Z are left alone: the NVIDIA app hooks them globally.
ALT+V/P/T/M are left free for Claude Code.

### Nushell

| | |
|---|---|
| `Tab` | completions (carapace adds git, cargo, npm, docker…) |
| `→` | accept the grey history suggestion |
| `CTRL+R` | fuzzy history search (fzf) |
| `z <name>` | jump to a visited folder (zoxide) |
| `ll`, `cat`, `grep` | aliases: `ls -la`, raw `open`, ripgrep |
