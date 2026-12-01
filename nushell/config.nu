# Nushell config. Docs: https://www.nushell.sh/book/configuration.html
#
# Lives in the dotfiles repo; nu's real config.nu ($nu.config-path) is a
# one-line loader:  source D:/Projects/dotfiles/nushell/config.nu
#
# Starship (prompt), zoxide (`z`) and carapace are loaded from
# vendor/autoload/ in nu's own config dir (machine-specific, not in the repo).
# Generate them on a new machine, and again after upgrading a tool:
#   starship init nu | save -f ($nu.data-dir | path join vendor autoload starship.nu)
#   zoxide init nushell | save -f ($nu.data-dir | path join vendor autoload zoxide.nu)
#   carapace _carapace nushell | save -f ($nu.data-dir | path join vendor autoload carapace.nu)
# Carapace = Tab completion for external tools (git, cargo, docker, npm...).

# winget puts some tools (zoxide) in their own package folder and adds that
# to the user PATH. A terminal started before the install doesn't see it, so
# add those folders here too. (On Windows nu's PATH variable is `Path`.)
# glob treats backslashes as escapes, so give it forward slashes
let winget_pkgs = (($env.LOCALAPPDATA | str replace --all '\' '/') + '/Microsoft/WinGet/Packages')
let winget_dirs = (
  glob $'($winget_pkgs)/ajeetdsouza.zoxide_*'
  | append (glob $'($winget_pkgs)/rsteube.Carapace_*')
  | append ($env.LOCALAPPDATA | path join Microsoft WinGet Links)
  | where {|d| $d | path exists }
)
$env.Path = ($env.Path | prepend ($winget_dirs | where {|d| $d not-in $env.Path }))

# Starship's config sits next to this file in the dotfiles repo
# (../starship/starship.toml), wherever the repo is cloned.
const starship_toml = (path self ../starship/starship.toml)
$env.STARSHIP_CONFIG = $starship_toml

# No welcome banner on every new tab.
$env.config.show_banner = false

# Rounded table borders, like the WezTerm tabs.
$env.config.table.mode = 'rounded'

# ---------------------------------------------------------------- aliases --
# Unix habits that differ in nu.
# `cat file` prints the raw text (nu's `open` would parse .toml/.json into a table).
alias cat = open --raw
# `ll` like on Linux/macOS: everything, long listing.
alias ll = ls -la
# ripgrep is installed; `grep pattern` searches files like grep -rn would.
alias grep = rg

# ------------------------------------------------------------ CTRL+R (fzf) --
# Fuzzy-search history (newest first, no duplicates) and put the pick on the
# command line. Esc cancels and leaves the line untouched.
$env.config.keybindings ++= [{
  name: fzf_history
  modifier: control
  keycode: char_r
  mode: [emacs, vi_insert, vi_normal]
  event: {
    send: executehostcommand
    cmd: "try { let pick = (history | get command | reverse | uniq | str join (char nl) | fzf --height 40% --layout reverse --scheme history --no-sort --prompt 'history ❯ ' | str trim); if ($pick | is-not-empty) { commandline edit --replace $pick } }"
  }
}]
