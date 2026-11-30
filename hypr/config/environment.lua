-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃                   Environment Configuration                 ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
-- hl.env(name, value [, also_export_to_dbus])

-- Cursor (also exported to dbus/systemd so portals and apps agree)
hl.env("HYPRCURSOR_SIZE", "24", true)
hl.env("XCURSOR_SIZE",    "24", true)
hl.env("QT_CURSOR_SIZE",  "24", true)
hl.env("XCURSOR_THEME",   "breeze_cursors")      -- dark cursor (Breeze Dark), matches the theme

-- ── NVIDIA (GTX 1080, proprietary 580xx driver) ──
-- https://wiki.hypr.land/Nvidia/
hl.env("LIBVA_DRIVER_NAME",         "nvidia")     -- VA-API hardware video decode via NVIDIA
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")     -- use NVIDIA GLX vendor
hl.env("NVD_BACKEND",               "direct")     -- NVDEC direct backend (driver >= 555)

-- ── Wayland app hints ──
hl.env("MOZ_ENABLE_WAYLAND",          "1")        -- Firefox native Wayland
hl.env("QT_QPA_PLATFORM",             "wayland;xcb") -- Qt: prefer Wayland, fall back to X11
hl.env("QT_QPA_PLATFORMTHEME",        "kde")      -- Qt apps (Dolphin etc.) follow the KDE Everforest scheme
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")    -- Electron apps: native Wayland when possible
hl.env("_JAVA_AWT_WM_NONREPARENTING", "1")        -- fix blank/grey Java GUI windows

-- NOTE: do NOT force SDL_VIDEODRIVER=wayland globally — it breaks games.
-- Unity titles pick a buggy native-Wayland backend and exit at the splash screen;
-- newer Ren'Py fails creating its shaped presplash window. Leaving it unset lets
-- SDL2 use X11/XWayland (stable), while SDL3 apps still choose Wayland on their own.
-- Per-game override if you ever want native Wayland:  SDL_VIDEODRIVER=wayland ./game
