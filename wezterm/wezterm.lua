-- WezTerm configuration
-- Tuned for terminal image rendering (yomu, chafa, imgcat) while staying a
-- comfortable general-purpose shell.
--
-- Reload: WezTerm watches this file and applies changes on save.
-- Docs: https://wezterm.org/config/lua/config/

local wezterm = require 'wezterm'
local act = wezterm.action
local config = wezterm.config_builder()

local YOMU = [[D:\Tools\yomu\target\release\yomu.exe]]

-- No --font-size here on purpose. A current WezTerm answers the cell-size
-- query, so yomu measures it; hardcoding a guess overrode the real value and
-- made every image render at roughly half scale. Pass --font-size WxH only if
-- the app reports it is guessing (visible under `?`).
local YOMU_ARGS = { YOMU }

-- ---------------------------------------------------------------- graphics --

-- The kitty graphics protocol: true pixels, GPU-blitted, no re-encode per
-- scroll. This is what yomu detects at startup and what makes a 12000px
-- webtoon strip scroll smoothly instead of stuttering.
config.enable_kitty_graphics = true

-- Deliberately NOT enabling enable_kitty_keyboard: it changes how key presses
-- are encoded (adding release events), which is unrelated to images and only
-- risks confusing TUI key handling.

-- ------------------------------------------------------------------- fonts --

-- Smaller cells mean more of them per pane, which gives image placement finer
-- granularity. Was 10.5pt; raised to 12.5pt for readability.
config.font = wezterm.font_with_fallback {
  'JetBrainsMono Nerd Font',
  'Cascadia Code',
  'Segoe UI Symbol', -- ★ and friends live here, not in the Nerd Font
  'Segoe UI Emoji',
}
config.font_size = 12.5
config.line_height = 1.0
config.cell_width = 1.0
config.freetype_load_target = 'Light'
config.warn_about_missing_glyphs = false

-- ------------------------------------------------------------- appearance --

-- Matches yomu's palette (src/ui/theme.rs) so the app and its terminal agree.
config.colors = {
  foreground = '#cdd6f4',
  background = '#16161e',
  cursor_bg = '#7aa2f7',
  cursor_fg = '#16161e',
  cursor_border = '#7aa2f7',
  selection_fg = '#cdd6f4',
  selection_bg = '#282c42',
  scrollbar_thumb = '#3c425a',
  split = '#3c425a',
  -- Cursor turns orange while a dead key / IME composition is pending.
  compose_cursor = '#ff9e64',

  ansi = {
    '#1a1c28', -- black
    '#f7768e', -- red
    '#9ece6a', -- green
    '#e0af68', -- yellow
    '#7aa2f7', -- blue
    '#bb9af7', -- magenta
    '#7dcfff', -- cyan
    '#a9b1d6', -- white
  },
  brights = {
    '#414868',
    '#ff899d',
    '#b9f27c',
    '#ffc777',
    '#8db0ff',
    '#c7a9ff',
    '#a4daff',
    '#cdd6f4',
  },

  tab_bar = {
    background = '#16161e',
    active_tab = { bg_color = '#282c42', fg_color = '#7aa2f7' },
    inactive_tab = { bg_color = '#16161e', fg_color = '#7a84a0' },
    inactive_tab_hover = { bg_color = '#1a1c28', fg_color = '#cdd6f4' },
    new_tab = { bg_color = '#16161e', fg_color = '#7a84a0' },
    new_tab_hover = { bg_color = '#282c42', fg_color = '#cdd6f4' },
  },
}

-- Tight padding: every pixel given back to the page being read.
config.window_padding = { left = 4, right = 4, top = 2, bottom = 0 }
config.use_fancy_tab_bar = false
-- Always shown now: it carries the window buttons (min/max/close) and is the
-- drag handle for moving the window. Moved to the top where buttons belong.
config.hide_tab_bar_if_only_one_tab = false
config.tab_bar_at_bottom = false
config.tab_max_width = 32
config.show_new_tab_button_in_tab_bar = true
config.window_background_opacity = 1.0 -- keep 1.0; transparency muddies artwork
-- Acrylic only shows when opacity < 1, so it is invisible until ALT+o.
config.win32_system_backdrop = 'Acrylic'

-- L4: thin bar cursor that fades in and out instead of hard blinking.
-- Apps can still request their own shape (vim's block in normal mode, etc.).
config.default_cursor_style = 'BlinkingBar'
config.cursor_thickness = '2px'
config.cursor_blink_rate = 700
-- 'Constant' = plain on/off blink. The EaseOut fade redrew the whole window
-- at animation_fps nonstop and cost ~27% of the GUI thread (measured
-- 2026-12-07), which made typed keys show up in bursts.
config.cursor_blink_ease_in = 'Constant'
config.cursor_blink_ease_out = 'Constant'

-- Unfocused panes fade so it is obvious where typing goes.
config.inactive_pane_hsb = { saturation = 0.8, brightness = 0.6 }

-- L2: no title bar; min/max/close live in the tab bar instead. Drag the
-- window by the empty part of the tab bar (CTRL+SHIFT+drag still works too).
config.window_decorations = 'INTEGRATED_BUTTONS|RESIZE'
config.integrated_title_button_style = 'Windows'

-- Traffic-light buttons: plain dots, filled with a symbol on hover.
local function button(glyph, color)
  return wezterm.format {
    { Background = { Color = '#16161e' } },
    { Foreground = { Color = color } },
    { Text = ' ' .. glyph .. ' ' },
  }
end
local DOT = '●'
local nf = wezterm.nerdfonts
config.tab_bar_style = {
  window_hide = button(DOT, '#e0af68'),
  window_hide_hover = button(nf.md_minus_circle, '#ffc777'),
  window_maximize = button(DOT, '#9ece6a'),
  window_maximize_hover = button(nf.md_plus_circle, '#b9f27c'),
  window_close = button(DOT, '#f7768e'),
  window_close_hover = button(nf.md_close_circle, '#ff899d'),
}

config.initial_cols = 140
config.initial_rows = 40

-- ------------------------------------------------------------ smoothness --

-- Raising max_fps past the default 60 is what makes held-down scrolling in a
-- long strip look continuous rather than stepped.
config.max_fps = 120
config.animation_fps = 60

-- This PC has three display adapters (NVIDIA RTX, the board's ASPEED chip and
-- Parsec's virtual display). OpenGL doesn't let us choose, and typing felt
-- laggy (keys arriving in bursts), so render with WebGpu pinned to the NVIDIA
-- card. Falls back to OpenGL if no NVIDIA adapter is found.
-- Check what's in use: CTRL+SHIFT+L (debug overlay).
config.front_end = 'OpenGL'
local ok_gpus, gpus = pcall(function() return wezterm.gui and wezterm.gui.enumerate_gpus() or {} end)
local nvidia
for _, gpu in ipairs(ok_gpus and gpus or {}) do
  if gpu.device_type == 'DiscreteGpu' and (gpu.name or ''):find('NVIDIA', 1, true) then
    if not nvidia or gpu.backend == 'Vulkan' then -- prefer Vulkan, else first match
      nvidia = gpu
    end
  end
end
if nvidia then
  config.front_end = 'WebGpu'
  config.webgpu_preferred_adapter = nvidia
  config.webgpu_power_preference = 'HighPerformance'
end

-- ------------------------------------------------------------- behaviour --

-- WezTerm spawns cmd.exe on Windows unless told otherwise.
-- Nushell is the default shell (config: D:\config\nushell\config.nu, prompt:
-- D:\config\starship.toml). PowerShell 7 is in the launch menu (right-click
-- the + button) for Windows-only tasks.
local NU = [[C:\Users\WO D\AppData\Local\Programs\nu\bin\nu.exe]]
config.default_prog = { NU }

-- WSL domains. A pane here talks to a real Unix PTY instead of going through
-- the Windows ConPTY layer, which strips the escape sequences that inline
-- image protocols are built on. This is the only way to get true kitty
-- graphics on Windows.
config.wsl_domains = wezterm.default_wsl_domains()

config.scrollback_lines = 10000
config.audible_bell = 'Disabled'
config.check_for_updates = false
config.adjust_window_size_when_changing_font_size = false

-- ------------------------------------------------------------------ keys --

-- ------------------------------------------------------- project launcher --

-- ALT+SHIFT+P: fuzzy-pick a folder under D:\Projects. Lists every top-level
-- folder, and the folders inside group folders like Unreal\, Unity\, Rust\
-- (a top-level folder that isn't a project itself). A folder counts as a
-- project when it has one of the MARKERS below; that also picks its icon.
-- Opening one creates a tab named after it: Claude Code on the left, a shell
-- on the right. Picking it again later just jumps to that tab.
local PROJECTS_ROOT = 'D:/Projects'
local nfp = wezterm.nerdfonts
local MARKERS = { -- first match wins
  { '*.uproject', nfp.md_unreal },
  { 'ProjectSettings', nfp.md_unity },
  { 'project.godot', nfp.dev_godot },
  { '*.toe', nfp.md_vector_bezier }, -- TouchDesigner
  { '*.blend', nfp.md_blender_software },
  { 'Cargo.toml', nfp.dev_rust },
  { 'package.json', nfp.dev_nodejs_small },
  { 'pyproject.toml', nfp.dev_python },
  { 'go.mod', nfp.dev_go },
  { 'build.zig', nfp.seti_zig },
  { '*.sln', nfp.md_language_csharp },
  { '.git', nfp.dev_git },
}

-- Icon for a project folder, or nil if it has no marker.
local function project_icon(dir)
  for _, m in ipairs(MARKERS) do
    if #wezterm.glob(dir .. '/' .. m[1]) > 0 then
      return m[2] or nfp.md_folder
    end
  end
end

-- On Windows the '*/' glob also matches files (e.g. .zip archives).
local function is_dir(path)
  return (pcall(wezterm.read_dir, path))
end

local function list_projects()
  local choices = {}
  local function add(dir, icon)
    local rel = dir:gsub('\\', '/'):gsub('/$', ''):sub(#PROJECTS_ROOT + 2)
    table.insert(choices, {
      id = PROJECTS_ROOT .. '/' .. rel,
      label = (icon or nfp.md_folder) .. '  ' .. rel:gsub('/', ' / '),
    })
  end
  for _, top in ipairs(wezterm.glob(PROJECTS_ROOT .. '/*/')) do
    top = top:gsub('[/\\]$', '')
    if is_dir(top) then
      local icon = project_icon(top)
      add(top, icon)
      if not icon then -- group folder: list what's inside too
        for _, sub in ipairs(wezterm.glob(top:gsub('\\', '/') .. '/*/')) do
          sub = sub:gsub('[/\\]$', '')
          if is_dir(sub) then
            add(sub, project_icon(sub))
          end
        end
      end
    end
  end
  table.sort(choices, function(a, b) return a.id:lower() < b.id:lower() end)
  return choices
end

-- Remember layouts across restarts (resurrect.wezterm plugin). About once a
-- minute, two things are saved: every window's tabs (splits, split sizes,
-- each pane's folder), and each project tab on its own under its name.
--   * WezTerm starting with no command rebuilds all the tabs.
--   * ALT+SHIFT+P on a project you closed rebuilds that tab's splits.
-- Panes come back as fresh shells; panes that were running Claude Code start
-- `claude --continue` (the last conversation in that folder).
-- Saved files: %APPDATA%\wezterm\plugins\...resurrect...\state\
--   workspace\default.json = all tabs, tab\<project>.json = one project tab.
-- Delete a project's tab file to get the default Claude + shell layout back.
local ok_res, resurrect = pcall(wezterm.plugin.require, 'https://github.com/MLFlexer/resurrect.wezterm')
if not ok_res then
  wezterm.log_warn('resurrect.wezterm not loaded: ' .. tostring(resurrect))
  resurrect = nil
else
  resurrect.state_manager.set_max_nlines(0) -- layout only, no scrollback text
end

local function pane_is_claude(pane)
  local proc = (pane:get_foreground_process_name() or ''):lower()
  local title = pane:get_title() or ''
  return proc:find('claude', 1, true) ~= nil or title:find('^✳') ~= nil
    or title:find('^\226[\160-\163]') ~= nil or title:find('^\226\151[\144-\147]') ~= nil
end

-- The plugin only records programs that use the full-screen display, and
-- Claude Code doesn't, so mark Claude panes in the saved tree by position.
local function mark_claude(tab, tab_state)
  local claude_at = {}
  for _, p in ipairs(tab:panes_with_info()) do
    if pane_is_claude(p.pane) then
      claude_at[p.left .. ',' .. p.top] = true
    end
  end
  local function mark(node)
    if node then
      node.claude = claude_at[node.left .. ',' .. node.top]
      mark(node.right)
      mark(node.bottom)
    end
  end
  mark(tab_state and tab_state.pane_tree)
end

local function save_workspace(name)
  local state = { workspace = name, window_states = {} }
  for _, mux_win in ipairs(wezterm.mux.all_windows()) do
    if mux_win:get_workspace() == name then
      local win_state = resurrect.window_state.get_window_state(mux_win)
      for i, tab in ipairs(mux_win:tabs()) do
        mark_claude(tab, win_state.tabs[i])
        -- Project tabs (titled by ALT+SHIFT+P) are also kept on their own.
        local title = tab:get_title()
        if title and title ~= '' then
          resurrect.state_manager.save_state(win_state.tabs[i])
        end
      end
      table.insert(state.window_states, win_state)
    end
  end
  if #state.window_states > 0 then
    resurrect.state_manager.save_state(state)
  end
end

-- Called from update-right-status (runs every second or so); saves at most
-- once a minute.
local function autosave_layouts()
  if not resurrect then
    return
  end
  local now = os.time()
  if now - (wezterm.GLOBAL.layouts_saved_at or 0) < 60 then
    return
  end
  wezterm.GLOBAL.layouts_saved_at = now
  for _, name in ipairs(wezterm.mux.get_workspace_names()) do
    local ok, err = pcall(save_workspace, name)
    if not ok then
      wezterm.log_warn('saving layout ' .. name .. ' failed: ' .. tostring(err))
    end
  end
end

local function on_pane_restore(node)
  if node.claude then
    node.pane:send_text 'claude --continue\r'
  elseif node.alt_screen_active and node.process then
    node.pane:send_text(wezterm.shell_join_args(node.process.argv) .. '\r')
  end
end

local RESTORE_OPTS = { relative = true, resize_window = false, on_pane_restore = on_pane_restore }

local function load_saved(name, kind)
  if not resurrect then
    return nil
  end
  local ok, state = pcall(resurrect.state_manager.load_state, name, kind)
  if ok and type(state) == 'table' and next(state) then
    return state
  end
end

-- Started with no command: bring back every tab from last time.
wezterm.on('gui-startup', function(cmd)
  if cmd and cmd.args then
    wezterm.mux.spawn_window(cmd)
    return
  end
  local state = load_saved('default', 'workspace')
  local first = state and state.window_states and state.window_states[1]
  local root = first and first.tabs and first.tabs[1] and first.tabs[1].pane_tree
  local cwd = root and root.cwd ~= '' and root.cwd or nil
  local _, _, mux_win = wezterm.mux.spawn_window { cwd = cwd }
  if root then
    -- don't let the autosave overwrite the file before the restore is done
    wezterm.GLOBAL.layouts_saved_at = os.time()
    local ok, err = pcall(resurrect.workspace_state.restore_workspace, state, {
      window = mux_win,
      relative = true,
      resize_window = false,
      on_pane_restore = on_pane_restore,
    })
    if not ok then
      wezterm.log_warn('restoring tabs failed: ' .. tostring(err))
    end
  end
end)

-- ALT+SHIFT+P result: jump to the project's tab if it is open in this window;
-- otherwise open a new tab, rebuilding its saved splits if there are any, else
-- Claude Code on the left and a shell on the right.
local function open_project(window, pane, path)
  local name = path:match('([^/]+)$')
  local mux_win = window:mux_window()
  for _, tab in ipairs(mux_win:tabs()) do
    if tab:get_title() == name then
      tab:activate()
      return
    end
  end
  local saved = load_saved(name, 'tab')
  local root = saved and saved.pane_tree
  local tab, main = mux_win:spawn_tab { cwd = (root and root.cwd ~= '' and root.cwd) or path }
  tab:set_title(name)
  if root then
    local opts = { pane = main }
    for k, v in pairs(RESTORE_OPTS) do
      opts[k] = v
    end
    resurrect.tab_state.restore_tab(tab, saved, opts)
    tab:set_title(name)
  else
    main:split { direction = 'Right', size = 0.4, cwd = path }
    main:send_text 'claude\r'
    main:activate()
  end
  tab:activate()
end

local pick_project = wezterm.action_callback(function(window, pane)
  window:perform_action(
    act.InputSelector {
      title = 'Open project',
      fuzzy = true,
      fuzzy_description = 'Project: ',
      choices = list_projects(),
      action = wezterm.action_callback(function(win, p, id)
        if id then
          open_project(win, p, id)
        end
      end),
    },
    pane
  )
end)

-- No leader key: everything is a single ALT chord. CTRL+A goes back to the
-- shell (jump to line start).
--
-- ALT letters deliberately left free because Claude Code / the shell use
-- them: V (paste image), P (model picker), T (thinking), M, B/F/D (word
-- movement). Things that would want those letters use ALT+SHIFT instead.

config.keys = {
  -- One-chord splits: ALT+\ side by side, ALT+- top/bottom, ALT+x close.
  { key = '\\', mods = 'ALT', action = act.SplitHorizontal { domain = 'CurrentPaneDomain' } },
  { key = '-', mods = 'ALT', action = act.SplitVertical { domain = 'CurrentPaneDomain' } },
  { key = 'x', mods = 'ALT', action = act.CloseCurrentPane { confirm = false } },
  -- One-chord pane switching: ALT + h/j/k/l or ALT + arrows.
  { key = 'h', mods = 'ALT', action = act.ActivatePaneDirection 'Left' },
  { key = 'j', mods = 'ALT', action = act.ActivatePaneDirection 'Down' },
  { key = 'k', mods = 'ALT', action = act.ActivatePaneDirection 'Up' },
  { key = 'l', mods = 'ALT', action = act.ActivatePaneDirection 'Right' },
  { key = 'LeftArrow', mods = 'ALT', action = act.ActivatePaneDirection 'Left' },
  { key = 'DownArrow', mods = 'ALT', action = act.ActivatePaneDirection 'Down' },
  { key = 'UpArrow', mods = 'ALT', action = act.ActivatePaneDirection 'Up' },
  { key = 'RightArrow', mods = 'ALT', action = act.ActivatePaneDirection 'Right' },
  -- The NVIDIA app hooks ALT+Z and ALT+R globally (even with SHIFT held: the
  -- R key-down never reaches WezTerm), so zoom/resize avoid those letters.
  -- ALT+= zoom the current pane (toggle).
  { key = '=', mods = 'ALT', action = act.TogglePaneZoomState },
  -- ALT+SHIFT+h/j/k/l resize directly; hold to keep resizing.
  { key = 'H', mods = 'ALT|SHIFT', action = act.AdjustPaneSize { 'Left', 3 } },
  { key = 'J', mods = 'ALT|SHIFT', action = act.AdjustPaneSize { 'Down', 3 } },
  { key = 'K', mods = 'ALT|SHIFT', action = act.AdjustPaneSize { 'Up', 3 } },
  { key = 'L', mods = 'ALT|SHIFT', action = act.AdjustPaneSize { 'Right', 3 } },
  -- ALT+SHIFT+W new PowerShell 7 tab, for Windows-only tasks.
  { key = 'W', mods = 'ALT|SHIFT', action = act.SpawnCommandInNewTab { args = { 'pwsh.exe', '-NoLogo' } } },
  -- ALT+SHIFT+P open a project as a workspace; ALT+SHIFT+S switch workspace.
  { key = 'P', mods = 'ALT|SHIFT', action = pick_project },
  { key = 'S', mods = 'ALT|SHIFT', action = act.ShowLauncherArgs { flags = 'FUZZY|WORKSPACES', title = 'Workspaces' } },
  -- ALT+1..9 jump to tab N.
  { key = '1', mods = 'ALT', action = act.ActivateTab(0) },
  { key = '2', mods = 'ALT', action = act.ActivateTab(1) },
  { key = '3', mods = 'ALT', action = act.ActivateTab(2) },
  { key = '4', mods = 'ALT', action = act.ActivateTab(3) },
  { key = '5', mods = 'ALT', action = act.ActivateTab(4) },
  { key = '6', mods = 'ALT', action = act.ActivateTab(5) },
  { key = '7', mods = 'ALT', action = act.ActivateTab(6) },
  { key = '8', mods = 'ALT', action = act.ActivateTab(7) },
  { key = '9', mods = 'ALT', action = act.ActivateTab(-1) }, -- 9 = last tab
  -- ALT+o: toggle frosted glass for this window (solid again for reading).
  {
    key = 'o',
    mods = 'ALT',
    action = wezterm.action_callback(function(window, _)
      local overrides = window:get_config_overrides() or {}
      if overrides.window_background_opacity then
        overrides.window_background_opacity = nil
      else
        overrides.window_background_opacity = 0.85
      end
      window:set_config_overrides(overrides)
    end),
  },

  -- Launch the reader in a new tab.
  {
    key = 'y',
    mods = 'CTRL|SHIFT',
    action = act.SpawnCommandInNewTab { args = YOMU_ARGS },
  },
  -- A WSL pane: where inline images actually work on Windows.
  {
    key = 'w',
    mods = 'CTRL|SHIFT',
    action = act.SpawnCommandInNewTab { domain = { DomainName = 'WSL:Ubuntu' } },
  },
  { key = 'F11', mods = 'NONE', action = act.ToggleFullScreen },
  { key = 'C', mods = 'CTRL|SHIFT', action = act.CopyTo 'Clipboard' },
  { key = 'V', mods = 'CTRL|SHIFT', action = act.PasteFrom 'Clipboard' },
  { key = '0', mods = 'CTRL', action = act.ResetFontAndWindowSize },
}

-- Right-click the new-tab button for this menu.
config.launch_menu = {
  { label = 'yomu — manga reader', args = YOMU_ARGS },
  { label = 'Nushell', args = { NU } },
  { label = 'PowerShell 7', args = { 'pwsh.exe', '-NoLogo' } },
  { label = 'Windows PowerShell 5.1 (old)', args = { 'powershell.exe', '-NoLogo' } },
  { label = 'Git Bash', args = { [[C:\Program Files\Git\bin\bash.exe]], '-l' } },
  { label = 'cmd', args = { 'cmd.exe' } },
  { label = 'WSL: Ubuntu', domain = { DomainName = 'WSL:Ubuntu' } },
}

-- ---------------------------------------------------------- status/alerts --

-- Right side of the tab bar: "● N waiting", then workspace, git branch,
-- folder and clock.
-- Setting the status also forces the tab bar to redraw, which is what makes a
-- bell's orange tab appear immediately instead of on the next tab switch.
-- 8: git branch read straight from .git/HEAD (no git process), cached 5s.
local git_cache = {}
local function git_branch(dir)
  local now = os.time()
  local c = git_cache[dir]
  if c and now - c.t < 5 then
    return c.b
  end
  local b, d = nil, dir
  for _ = 1, 15 do
    local f = io.open(d .. '/.git/HEAD', 'r')
    if f then
      local head = f:read '*l' or ''
      f:close()
      b = head:match 'ref: refs/heads/(.+)' or head:sub(1, 7) -- detached: short hash
      break
    end
    local parent = d:match '^(.*)[/\\][^/\\]+$'
    if not parent or parent == d then
      break
    end
    d = parent
  end
  git_cache[dir] = { t = now, b = b }
  return b
end

local function pane_dir(pane)
  local url = pane and pane:get_current_working_dir()
  if not url then
    return nil
  end
  local p = url.file_path or tostring(url):gsub('^file://', '')
  p = p:gsub('^/(%a:)', '%1'):gsub('[/\\]+$', '') -- "/D:/x/" -> "D:/x"
  return p
end

local function seg(icon, text, color)
  return {
    { Foreground = { Color = color } },
    { Text = icon .. ' ' },
    { Foreground = { Color = '#7a84a0' } },
    { Text = text .. '   ' },
  }
end

local function refresh_status(window)
  local out = {}
  local function add(items)
    for _, it in ipairs(items) do
      table.insert(out, it)
    end
  end

  local rung = wezterm.GLOBAL.rung or {}
  local waiting = 0
  for _, t in ipairs(window:mux_window():tabs()) do
    for _, p in ipairs(t:panes()) do
      if rung[tostring(p:pane_id())] then
        waiting = waiting + 1
      end
    end
  end
  if waiting > 0 then
    add {
      { Foreground = { Color = '#ff9e64' } },
      { Text = '● ' .. waiting .. ' waiting   ' },
    }
  end

  local ws = window:active_workspace()
  if ws ~= 'default' then
    add(seg(wezterm.nerdfonts.md_view_dashboard, ws, '#bb9af7'))
  end
  local dir = pane_dir(window:active_pane())
  if dir then
    local branch = git_branch(dir)
    if branch then
      add(seg(wezterm.nerdfonts.dev_git_branch, branch, '#9ece6a'))
    end
    add(seg(wezterm.nerdfonts.md_folder, dir:match '([^/\\]+)$' or dir, '#7aa2f7'))
  end
  add(seg(wezterm.nerdfonts.md_clock_outline, wezterm.strftime '%H:%M', '#e0af68'))

  window:set_right_status(wezterm.format(out))
end

wezterm.on('update-right-status', function(window, _)
  refresh_status(window)
  autosave_layouts()
end)

-- OSC 9 / 777 toasts (Claude Code "iterm2" channel) are shown unless they come
-- from the tab you are looking at.
config.notification_handling = 'SuppressFromFocusedTab'

-- A bell from a pane you are not looking at (Claude Code "terminal_bell"
-- channel, or a long build ending with a beep) raises a Windows toast and
-- marks its tab orange until you visit it.
wezterm.GLOBAL.rung = wezterm.GLOBAL.rung or {}
local last_toast = {}

wezterm.on('bell', function(window, pane)
  local id = tostring(pane:pane_id())
  local looking = window:is_focused() and window:active_pane():pane_id() == pane:pane_id()
  if looking then
    return
  end
  local rung = wezterm.GLOBAL.rung
  if not rung[id] then
    wezterm.GLOBAL.rung_count = (wezterm.GLOBAL.rung_count or 0) + 1
  end
  rung[id] = true
  wezterm.GLOBAL.rung = rung
  refresh_status(window) -- redraw the tab bar now so the orange mark shows
  local now = os.time()
  if (last_toast[id] or 0) + 5 <= now then -- at most one toast per pane per 5s
    last_toast[id] = now
    window:toast_notification('WezTerm', pane:get_title() .. ' needs you', nil, 4000)
  end
end)

-- L1: two-tone tabs. Active/waiting tabs are a pill: coloured icon cap on
-- the left joined to a dark title section. Other tabs are just a dim icon +
-- title with no pill, so colour only appears where it means something.
local CAP_L = wezterm.nerdfonts.ple_left_half_circle_thick
local CAP_R = wezterm.nerdfonts.ple_right_half_circle_thick
local BAR_BG = '#16161e'
local SURFACE = '#282c42'

local nf = wezterm.nerdfonts
-- Matched against the foreground process name, then the pane title.
local ICONS = {
  { 'claude', nf.md_creation },
  { 'cargo', nf.dev_rust },
  { 'rustc', nf.dev_rust },
  { 'yomu', nf.md_book_open_variant },
  { 'nvim', nf.custom_vim },
  { 'vim', nf.custom_vim },
  { 'git', nf.dev_git },
  { 'node', nf.dev_nodejs_small },
  { 'python', nf.dev_python },
  { 'ssh', nf.md_server },
  { 'wsl', nf.linux_ubuntu },
  { 'bash', nf.cod_terminal_bash },
  { 'powershell', nf.md_powershell },
  { 'pwsh', nf.md_powershell },
  { 'cmd', nf.cod_terminal_cmd },
}
local SHELLS = { powershell = true, pwsh = true, nu = true, cmd = true, bash = true, wsl = true, wslhost = true }

local function basename(s)
  return (s or ''):gsub('[\\/]+$', ''):match('([^\\/]+)$') or ''
end

local function tab_icon_and_label(tab)
  local pane = tab.active_pane
  local proc = basename(pane.foreground_process_name):lower():gsub('%.exe$', '')
  local title = pane.title or ''
  local hay = proc .. ' ' .. title:lower()
  if pane.domain_name and pane.domain_name:match('^WSL') then
    hay = hay .. ' wsl'
  end

  local icon = nf.cod_terminal
  -- Claude Code runs under node and titles the tab with the task name, but
  -- always starts it with ✳, a braille spinner (U+2800-28FF) or a ◐◓◑◒
  -- progress circle (U+25D0-25D3) — use that.
  if proc:find('claude', 1, true) or title:find('^✳') or title:find('^\226[\160-\163]')
    or title:find('^\226\151[\144-\147]') then
    icon = nf.md_creation
  elseif proc == 'nu' then -- exact match: "nu" is a substring of too many titles
    icon = nf.md_chevron_triple_right
  else
    for _, pair in ipairs(ICONS) do
      if hay:find(pair[1], 1, true) then
        icon = pair[2]
        break
      end
    end
  end

  local label = tab.tab_title
  if not label or #label == 0 then
    -- A bare shell titles itself with its exe path; the folder says more.
    local cwd = pane.current_working_dir
    if (SHELLS[proc] or title:match('%.exe$')) and cwd then
      label = basename(cwd.file_path or tostring(cwd))
    else
      label = title
    end
  end
  -- Apps like Claude Code prefix their title with their own glyph or spinner
  -- ("✳ Claude Code"); drop single leading symbols so only our icon shows.
  -- One char + space only, so a real non-Latin first word is kept.
  local stripped = label
  repeat
    label = stripped
    stripped = label:gsub('^[^%w%s][\128-\191]*%s+', '', 1)
  until stripped == label
  return icon, label
end

-- Shorten to `width` columns at a word boundary and end with "…", so a cut
-- never leaves a stray letter like "customization o".
local function fit(s, width)
  if wezterm.column_width(s) <= width then
    return s
  end
  local cut = wezterm.truncate_right(s, width - 1)
  local at_word = cut:match('^(.*%S)%s+%S*$')
  if at_word and wezterm.column_width(at_word) >= width / 2 then
    cut = at_word
  end
  return cut:gsub('%s+$', '') .. '…'
end

-- format-tab-title runs for every tab on every tab-bar redraw. Reading a
-- pane's foreground_process_name walks the Windows process tree each time,
-- and that alone held the GUI thread at ~30% (measured 2026-12-07). So the
-- icon and label are cached per pane and refreshed at most once a second.
-- Not keyed on the pane title: Claude Code animates a spinner in its title
-- several times a second, which would defeat the cache.
local tab_cache = {}
local function cached_icon_and_label(tab)
  local key = tab.tab_id .. ':' .. tab.active_pane.pane_id
  local now = os.time()
  local c = tab_cache[key]
  if c and c.t == now then
    return c.icon, c.label
  end
  local icon, label = tab_icon_and_label(tab)
  tab_cache[key] = { t = now, icon = icon, label = label }
  return icon, label
end

wezterm.on('format-tab-title', function(tab, _, _, _, hover, max_width)
  -- Walking tab.panes on every redraw is costly, so only do it while some
  -- pane is actually marked (rung_any is set by the bell handler).
  local flagged = false
  if (wezterm.GLOBAL.rung_count or 0) > 0 then
    local rung = wezterm.GLOBAL.rung
    local cleared = 0
    for _, p in ipairs(tab.panes) do
      local id = tostring(p.pane_id)
      if rung[id] then
        if tab.is_active then
          rung[id] = nil -- visiting the tab clears the mark
          cleared = cleared + 1
        else
          flagged = true
        end
      end
    end
    if cleared > 0 then -- writing GLOBAL re-serialises it; only do so on change
      wezterm.GLOBAL.rung = rung
      wezterm.GLOBAL.rung_count = math.max(0, (wezterm.GLOBAL.rung_count or 0) - cleared)
    end
  end

  local icon, label = cached_icon_and_label(tab)
  if flagged then
    label = '● ' .. label
  end
  -- room for caps, icon, padding and the gap between tabs
  label = fit(label, math.max(4, max_width - 8))

  if tab.is_active or flagged then
    local cap = tab.is_active and '#7aa2f7' or '#ff9e64'
    local text = tab.is_active and '#cdd6f4' or '#ff9e64'
    return {
      { Background = { Color = BAR_BG } },
      { Foreground = { Color = cap } },
      { Text = ' ' .. CAP_L },
      { Background = { Color = cap } },
      { Foreground = { Color = BAR_BG } },
      { Text = icon .. ' ' },
      { Background = { Color = SURFACE } },
      { Foreground = { Color = text } },
      { Text = ' ' .. label .. ' ' },
      { Background = { Color = BAR_BG } },
      { Foreground = { Color = SURFACE } },
      { Text = CAP_R },
    }
  end

  -- Inactive: no pill. Same width as a pill so tabs don't jump on switch.
  local icon_fg = hover and '#7aa2f7' or '#565f89'
  local text_fg = hover and '#cdd6f4' or '#7a84a0'
  return {
    { Background = { Color = BAR_BG } },
    { Foreground = { Color = icon_fg } },
    { Text = '  ' .. icon .. ' ' },
    { Foreground = { Color = text_fg } },
    { Text = ' ' .. label .. '  ' },
  }
end)

return config
