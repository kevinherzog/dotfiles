-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃                         Keybinds                            ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
-- https://wiki.hypr.land/configuring/core/binds/
-- Every bind has a description, so Super+Shift+/ (keybind search) lists it.

local p   = require("config.programs")
local dsp = hl.dsp
local M   = "SUPER"

-- bind(keys, action, description [, extra options])
local function bind(keys, action, desc, opts)
    opts = opts or {}
    opts.description = desc
    hl.bind(keys, action, opts)
end
local function run(cmd) return dsp.exec_cmd(cmd) end

-- Media keys: repeat while held, and keep working on the lock screen
local MEDIA = { repeating = true, locked = true }

-- ======= Apps & session =======
bind(M .. " + RETURN",    run(p.terminal),    "Open terminal (" .. p.terminal .. ")")
bind(M .. " + E",         run(p.filemanager), "Open file manager (" .. p.filemanager .. ")")
bind(M .. " + SPACE",     run(p.launcher),    "Application launcher")
bind(M .. " + L",         run("hyprlock"),    "Lock the screen")
bind(M .. " + SHIFT + M", run('loginctl terminate-user ""'), "Log out (end the user session)")
bind(M .. " + O",         run("killall -SIGUSR2 waybar"),    "Reload Waybar")
bind(M .. " + SHIFT + slash", run("~/.config/hypr/scripts/keybind-search.sh"), "Searchable keybind cheatsheet")
-- Widget dashboard (eww). No autostart on purpose: the first press cold-starts
-- the eww daemon, so it costs nothing at boot; later presses just toggle it.
bind(M .. " + D", run("eww open --toggle dashboard"), "Toggle the widget dashboard")

-- ======= Screenshots =======
bind("Print",        run(p.shot_region), "Screenshot of an area")
bind("CTRL + Print", run(p.shot_window), "Screenshot of the active window")
bind("ALT + Print",  run(p.shot_screen), "Screenshot of the active display")

-- ======= Window state =======
bind(M .. " + Q", dsp.window.close(),                     "Close current window")
bind(M .. " + V", dsp.window.float({ action = "toggle" }), "Toggle floating / tiling")
bind(M .. " + F", dsp.window.fullscreen(),                "Toggle fullscreen")
bind(M .. " + Y", dsp.window.pin(),                       "Pin window (shows on all workspaces)")
bind(M .. " + J", dsp.layout("togglesplit"),              "Toggle split direction")

-- ======= Groups (tabs) =======
bind(M .. " + K",   dsp.group.toggle(), "Toggle group mode for current window")
bind(M .. " + Tab", dsp.group.next(),   "Next window in the group")

-- ======= Gaps =======
bind(M .. " + SHIFT + G", function() hl.config({ general = { gaps_out = 5, gaps_in = 3 } }) end, "Restore default gaps")
bind(M .. " + G",         function() hl.config({ general = { gaps_out = 0, gaps_in = 0 } }) end, "Remove gaps between windows")

-- ======= Volume (shows the wob bar) =======
local WOB = "/tmp/$HYPRLAND_INSTANCE_SIGNATURE.wob"
local VOL = "pactl get-sink-volume @DEFAULT_SINK@ | grep -oP '\\d+(?=%)' | head -1 > " .. WOB
bind("XF86AudioRaiseVolume",
     run("pactl set-sink-volume @DEFAULT_SINK@ +5% && [ $(pactl get-sink-volume @DEFAULT_SINK@ | grep -oP '\\d+(?=%)' | head -1) -gt 100 ] && pactl set-sink-volume @DEFAULT_SINK@ 100%; " .. VOL),
     "Raise volume (max 100%)", MEDIA)
bind("XF86AudioLowerVolume", run("pactl set-sink-volume @DEFAULT_SINK@ -5% && " .. VOL), "Lower volume", MEDIA)
bind("XF86AudioMute",
     run("pactl set-sink-mute @DEFAULT_SINK@ toggle && { [ \"$(pactl get-sink-mute @DEFAULT_SINK@)\" = 'Mute: yes' ] && echo 0 > " .. WOB .. " || " .. VOL .. "; }"),
     "Mute / unmute", { locked = true })

-- ======= Playback =======
bind("XF86AudioPlay", run("playerctl play-pause"), "Play / pause",   { locked = true })
bind("XF86AudioNext", run("playerctl next"),       "Next track",     { locked = true })
bind("XF86AudioPrev", run("playerctl previous"),   "Previous track", { locked = true })

-- ======= Focus & move =======
local DIRS = { left = "l", right = "r", up = "u", down = "d" }
for key, d in pairs(DIRS) do
    bind(M .. " + " .. key,         dsp.focus({ direction = d }),        "Move focus " .. key)
    bind(M .. " + SHIFT + " .. key, dsp.window.move({ direction = d }),  "Move window " .. key)
end
bind(M .. " + grave", dsp.focus({ monitor = "+1" }), "Jump focus to the other monitor")

-- Mouse: Super + left-drag moves, Super + right-drag resizes
hl.bind(M .. " + mouse:272", dsp.window.drag(),   { mouse = true, description = "Drag window" })
hl.bind(M .. " + mouse:273", dsp.window.resize(), { mouse = true, description = "Resize window" })

-- ======= Resize =======
-- Super+R enters resize mode: arrows or h/j/k/l resize, Escape leaves.
local STEP = 15
local RESIZE = {
    right = {  STEP, 0 }, left = { -STEP, 0 }, up = { 0, -STEP }, down = { 0,  STEP },
    l     = {  STEP, 0 }, h    = { -STEP, 0 }, k  = { 0, -STEP }, j    = { 0,  STEP },
}
bind(M .. " + R", dsp.submap("resize"), "Enter window resize mode")
hl.define_submap("resize", function()
    for key, v in pairs(RESIZE) do
        bind(key, dsp.window.resize({ x = v[1], y = v[2], relative = true }), "Resize (resize mode)", { repeating = true })
    end
    bind("escape", dsp.submap("reset"), "Leave resize mode")
end)
-- Quick resize without the mode (Super is included because Ctrl+Shift+arrows
-- is word selection in text editors)
for key, v in pairs(RESIZE) do
    bind(M .. " + CTRL + SHIFT + " .. key, dsp.window.resize({ x = v[1], y = v[2], relative = true }), "Resize window", { repeating = true })
end

-- ======= Workspaces =======
for i = 1, 10 do
    local key = tostring(i % 10)   -- workspace 10 is on key 0
    bind(M .. " + " .. key,            dsp.focus({ workspace = i }),                         "Switch to workspace " .. i)
    bind(M .. " + CTRL + " .. key,     dsp.window.move({ workspace = i }),                   "Move window and go to workspace " .. i)
    bind(M .. " + SHIFT + " .. key,    dsp.window.move({ workspace = i, follow = false }),   "Move window silently to workspace " .. i)
end
bind(M .. " + CTRL + left",  dsp.window.move({ workspace = "-1" }), "Move window to the previous workspace")
bind(M .. " + CTRL + right", dsp.window.move({ workspace = "+1" }), "Move window to the next workspace")

bind(M .. " + PERIOD",     dsp.focus({ workspace = "e+1" }), "Next existing workspace")
bind(M .. " + COMMA",      dsp.focus({ workspace = "e-1" }), "Previous existing workspace")
bind(M .. " + mouse_down", dsp.focus({ workspace = "e+1" }), "Next existing workspace")
bind(M .. " + mouse_up",   dsp.focus({ workspace = "e-1" }), "Previous existing workspace")
bind(M .. " + slash",      dsp.focus({ workspace = "previous" }), "Back to the previous workspace")

-- ======= Special workspaces (scratchpads) =======
bind(M .. " + minus", dsp.window.move({ workspace = "special:special" }), "Move window to the special workspace")
bind(M .. " + equal", dsp.workspace.toggle_special("special"),           "Toggle the special workspace")
bind(M .. " + T",     dsp.workspace.toggle_special("term"),              "Drop-down terminal (keeps running when hidden)")
bind(M .. " + F1",    dsp.workspace.toggle_special("scratchpad"),        "Toggle the scratchpad")
bind(M .. " + ALT + SHIFT + F1", dsp.window.move({ workspace = "special:scratchpad", follow = false }), "Move window to the scratchpad")
