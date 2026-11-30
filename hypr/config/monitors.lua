-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃                     Monitor Configuration                   ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
-- https://wiki.hypr.land/configuring/core/monitors/
--
-- Monitors are matched by description (make + model; append the serial if you own two of the same), so the layout survives
-- replugging or swapping ports. If you change a monitor, run
--     hyprctl monitors all | grep description
-- and update ONLY the two lines below — everything else follows.

local LEFT  = "desc:Acer Technologies ED242QR"       -- 1920x1080@75, usually HDMI-A-1
local RIGHT = "desc:Samsung Electric Company S22D300"  -- 1920x1080@60, usually DP-1

-- Fallback for any monitor not matched below (a TV, a new screen …)
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

hl.monitor({ output = LEFT,  mode = "1920x1080@75", position = "0x0",    scale = 1 })
hl.monitor({ output = RIGHT, mode = "1920x1080@60", position = "1920x0", scale = 1 })

-- Per-monitor workspaces: Super+1..5 = LEFT screen, Super+6..0 = RIGHT screen.
for i = 1, 10 do
    hl.workspace_rule({
        workspace = tostring(i),
        monitor   = (i <= 5) and LEFT or RIGHT,
        default   = (i == 1 or i == 6),
    })
end

-- Scaling notes (unused at 1080p):
--   hl.config({ xwayland = { force_zero_scaling = true } })  -- unscale XWayland apps
--   hl.env("GDK_SCALE", "2")                                 -- integer GTK scaling
