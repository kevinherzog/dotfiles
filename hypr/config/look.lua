-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃           Look & feel: layout, decoration, animations       ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
-- Option reference: https://wiki.hypr.land/configuring/core/config-options/

local c = require("config.colors")

hl.config({
    general = {
        gaps_in     = 3,
        gaps_out    = 5,
        border_size = 3,
        col = {
            active_border   = c.lgreen,
            inactive_border = c.mblue,
        },
        layout = "dwindle",   -- dwindle | master | scrolling
        snap   = { enabled = true },
    },

    decoration = {
        active_opacity = 1,
        rounding       = 4,
        blur = {
            size   = 15,
            passes = 2,       -- more passes = more GPU work
            xray   = true,
        },
        shadow = { enabled = false },
    },

    group = {
        col = {
            border_active          = c.dgreen,
            border_inactive        = c.lgreen,
            border_locked_active   = c.mgreen,
            border_locked_inactive = c.dblue,
        },
        groupbar = {
            font_family = "Fira Sans",
            text_color  = c.dblue,
            col = {
                active          = c.dgreen,
                inactive        = c.lgreen,
                locked_active   = c.mgreen,
                locked_inactive = c.dblue,
            },
        },
    },

    misc = {
        font_family           = "Fira Sans",
        splash_font_family    = "Fira Sans",
        disable_hyprland_logo = true,
        col                   = { splash = c.lgreen },
        background_color      = c.dblue,
        enable_swallow        = true,
        swallow_regex         = "^(nautilus|nemo|thunar|btrfs-assistant.)$",
        focus_on_activate     = true,
        vrr                   = 2,   -- 0 off · 1 on · 2 fullscreen only
    },

    render = {
        direct_scanout = true,
    },

    dwindle = {
        preserve_split = true,   -- keep split direction when opening/closing windows
    },

    master = {
        new_status           = "master",
        special_scale_factor = 0.8,
    },

    animations = { enabled = true },
})

-- ── Animations ──
hl.curve("overshot", { type = "bezier", points = { {0.13, 0.99}, {0.29, 1.1} } })

hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4, bezier = "overshot", style = "slide" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 5, bezier = "default",  style = "popin 80%" })
hl.animation({ leaf = "border",        enabled = true, speed = 5, bezier = "default" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 6, bezier = "overshot", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 6, bezier = "overshot", style = "slidefade 80%" })

-- "Smart gaps" (no gaps around a lone window) — uncomment to enable:
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
