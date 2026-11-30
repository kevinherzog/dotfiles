-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃                 CachyOS Hyprland Configuration              ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
--
-- Hyprland 0.57+ reads only this Lua file (the old hyprland.conf format is gone).
-- API reference:  /usr/share/hypr/stubs/hl.meta.lua   ·   https://wiki.hypr.land/
-- Check for errors without restarting:
--     Hyprland --verify-config -c ~/.config/hypr/hyprland.lua
--
-- Each module lives in ~/.config/hypr/config/<name>.lua.

require("config.monitors")     -- screens + which workspaces live on which screen
require("config.environment")  -- env vars (NVIDIA, Wayland hints, cursor)
require("config.autostart")    -- wallpaper, waybar, mako, polkit, idle …
require("config.look")         -- gaps, borders, blur, animations, groups, misc
require("config.input")        -- mouse / keyboard / gestures
require("config.keybinds")     -- all shortcuts (Super+Shift+/ to search them)
require("config.rules")        -- window rules + layer rules

-- Personal overrides that should survive future clean-ups:
-- require("config.user")
