-- ~/.config/wezterm/wezterm.lua
-- Sane WezTerm config: WSL by default, JetBrainsMono Nerd Font, pane keybinds for LazyVim.
local wezterm = require("wezterm")
local config = wezterm.config_builder()
local act = wezterm.action

-- === Shell / default program =============================================
-- Launch straight into the DEFAULT WSL distro in its home dir.
-- Portable: no hardcoded distro name (set your default with `wsl --set-default <name>`).
config.default_prog = { "wsl.exe", "~" }

-- === Appearance ==========================================================
config.font = wezterm.font_with_fallback({
  "JetBrainsMono Nerd Font",
  "Segoe UI Emoji",
})
config.font_size = 11.0
config.line_height = 1.0
config.colors = { -- Everforest Dark (Medium), same as Ghostty
  background = "#2d353b", foreground = "#d3c6aa", cursor_bg = "#a7c080", cursor_fg = "#2d353b",
  selection_bg = "#475258", selection_fg = "#d3c6aa",
  ansi = { "#343f44", "#e67e80", "#a7c080", "#dbbc7f", "#7fbbb3", "#d699b6", "#83c092", "#d3c6aa" },
  brights = { "#859289", "#e67e80", "#a7c080", "#dbbc7f", "#7fbbb3", "#d699b6", "#83c092", "#d3c6aa" },
}

-- Background: blurred image drawn INSIDE WezTerm (independent of GPU/desktop
-- compositing, so it works even though window transparency didn't).
-- Two layers: the image (dimmed) + a dark veil so text stays readable.
config.window_background_opacity = 1.0
config.background = {
  {
    -- Portable path: resolves to wherever this config lives on any machine.
    source = { File = wezterm.config_dir .. "/bg-blurred.png" },
    horizontal_align = "Center",
    vertical_align = "Middle",
    width = "Cover",
    height = "Cover",
    hsb = { brightness = 0.15, hue = 1.0, saturation = 1.0 }, -- lower = darker image
  },
  {
    source = { Color = "#0f1218" },
    width = "100%",
    height = "100%",
    opacity = 0.60, -- dark veil for text contrast; raise toward 0.85 = darker/more readable
  },
}

config.window_padding = { left = 8, right = 8, top = 6, bottom = 4 }
config.window_decorations = "RESIZE"
config.initial_cols = 180
config.initial_rows = 45
config.adjust_window_size_when_changing_font_size = false

-- === Tab bar =============================================================
config.use_fancy_tab_bar = false
config.hide_tab_bar_if_only_one_tab = true
config.tab_bar_at_bottom = false
config.tab_max_width = 32

-- === Performance =========================================================
config.max_fps = 144
config.animation_fps = 60
config.front_end = "WebGpu"
config.scrollback_lines = 10000

-- === Keybindings (panes/tabs — complements a LazyVim workflow) ===========
config.keys = {
  -- Splits (use physical keys so Shift-remapping of \ and - doesn't break matching)
  { key = "phys:Backslash", mods = "CTRL|SHIFT", action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
  { key = "phys:Minus",     mods = "CTRL|SHIFT", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },
  -- Navigate panes
  { key = "h", mods = "CTRL|SHIFT", action = act.ActivatePaneDirection("Left") },
  { key = "l", mods = "CTRL|SHIFT", action = act.ActivatePaneDirection("Right") },
  { key = "k", mods = "CTRL|SHIFT", action = act.ActivatePaneDirection("Up") },
  { key = "j", mods = "CTRL|SHIFT", action = act.ActivatePaneDirection("Down") },
  -- Close pane
  { key = "w", mods = "CTRL|SHIFT", action = act.CloseCurrentPane({ confirm = true }) },
  -- Tabs
  { key = "t", mods = "CTRL|SHIFT", action = act.SpawnTab("CurrentPaneDomain") },
  { key = "[", mods = "CTRL|SHIFT", action = act.ActivateTabRelative(-1) },
  { key = "]", mods = "CTRL|SHIFT", action = act.ActivateTabRelative(1) },
  -- Clipboard (Windows-friendly)
  { key = "c", mods = "CTRL|SHIFT", action = act.CopyTo("Clipboard") },
  { key = "v", mods = "CTRL|SHIFT", action = act.PasteFrom("Clipboard") },
}

-- === Start in borderless fullscreen ======================================
-- Toggle fullscreen on launch. (Alt+Enter toggles it manually any time.)
wezterm.on("gui-startup", function(cmd)
  local _, _, window = wezterm.mux.spawn_window(cmd or {})
  window:gui_window():toggle_fullscreen()
end)

-- Per-machine overrides from local.lua next to this file, if it exists
local ok, over = pcall(dofile, wezterm.config_dir .. "/local.lua")
if ok and type(over) == "table" then
  for k, v in pairs(over) do config[k] = v end
end

return config
