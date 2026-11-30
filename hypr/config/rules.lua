-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃                  Window rules & layer rules                 ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
-- https://wiki.hypr.land/configuring/core/rules/
-- hl.window_rule({ match = { class = "regex", title = "regex", … }, <effect> = value, … })

local function float(match) hl.window_rule({ match = match, float = true }) end

-- ── Float dialogs, pickers and agents ──
float({ class = "^(org.pulseaudio.pavucontrol)$" })
float({ class = "^(blueman-manager)$" })
float({ class = "^(nm-connection-editor)$" })
float({ class = "^(zenity)$" })
float({ class = "^(CachyOSHello)$" })
float({ class = "^(xdg-desktop-portal-gtk|xdg-desktop-portal-kde|xdg-desktop-portal-hyprland)(.*)$" })
float({ class = "^(polkit-gnome-authentication-agent-1|hyprpolkitagent|org.kde.polkit-kde-authentication-agent-1)(.*)$" })
float({ class = "^(LibreWolf)$", title = "^(Picture-in-Picture)$" })
-- File dialogs etc. that report an empty class
float({ class = "^()$", title = "^(Save File)$" })
float({ class = "^()$", title = "^(Open File)$" })
float({ class = "^()$", title = "^(Picture in picture)$" })
float({ class = "^()$", title = "^(Steam - Self Updater)$" })

-- ── Picture-in-Picture & floating media players ──
hl.window_rule({ match = { title = "^(Picture-in-Picture)$" },                              float = true, size = "960 540" })
hl.window_rule({ match = { title = "^(imv|mpv|danmufloat|termfloat|nemo|ncmpcpp)$" },        float = true, size = "960 540" })
hl.window_rule({ match = { title = "^(danmufloat)$" },                                       pin = true })

-- ── Misc behaviour ──
hl.window_rule({ match = { class = "^(kitty|Alacritty)$" },   animation = "slide" })
hl.window_rule({ match = { class = "^(org.mozilla.firefox)$" }, no_blur = true })

-- XWayland drag fix (from the Hyprland defaults): invisible helper windows
-- that appear while dragging must not steal focus.
hl.window_rule({
    match    = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

-- ── Layer rules (bars, menus, wallpaper) ──
hl.layer_rule({ match = { namespace = "logout_dialog" }, animation = "slide top" })
hl.layer_rule({ match = { namespace = "waybar" },        animation = "slide down" })
hl.layer_rule({ match = { namespace = "wallpaper" },     animation = "fade" })
