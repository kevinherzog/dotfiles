-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃                      Input Configuration                    ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛

hl.config({
    input = {
        follow_mouse                = 2,   -- 0|1|2|3
        float_switch_override_focus = 2,

        -- Mouse feel — G502 is a high-DPI gaming mouse, so use raw 1:1 movement.
        sensitivity    = 0.0,     -- -1.0 .. 1.0 (0 = libinput default speed)
        accel_profile  = "flat",  -- no pointer acceleration (consistent, DPI-driven)
        force_no_accel = false,   -- keep libinput's flat handling (true = fully raw)
    },

    binds = {
        allow_workspace_cycles             = true,
        workspace_back_and_forth           = true,
        workspace_center_on                = 1,
        movefocus_cycles_fullscreen        = true,
        window_direction_monitor_fallback  = true,
    },
})

-- ── Touchpad / touchscreen gestures ──
hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })  -- switch workspace
hl.gesture({ fingers = 3, direction = "down",       action = "close" })      -- close window
hl.gesture({ fingers = 3, direction = "up",         action = "fullscreen" }) -- toggle fullscreen
hl.gesture({ fingers = 3, direction = "left",       action = "float" })      -- toggle float/tile
