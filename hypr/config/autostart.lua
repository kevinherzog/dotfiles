-- ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
-- ┃                    Autostart Configuration                  ┃
-- ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
-- Runs once when Hyprland starts (the old exec-once).

local p = require("config.programs")

hl.on("hyprland.start", function()
    -- Push the session environment to systemd/dbus first, so apps started
    -- through portals or systemd see WAYLAND_DISPLAY etc. (fixes slow app launches)
    hl.exec_cmd("dbus-update-activation-environment --systemd --all")

    hl.exec_cmd("swaybg -o '*' -i $HOME/Pictures/Wallpapers/everforest-green-forest.jpg -m fill")
    hl.exec_cmd("waybar")
    hl.exec_cmd("mako")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")

    -- Volume OSD: wob reads levels from a FIFO that the volume keys write to
    hl.exec_cmd([[bash -c 'f=/tmp/$HYPRLAND_INSTANCE_SIGNATURE.wob; mkfifo "$f" && tail -f "$f" | wob']])

    -- Lock after 5 min idle and before suspend
    hl.exec_cmd(p.idle)

    -- Code is already waiting on Super+2: Zed reopens the last project there, quietly
    hl.exec_cmd("zeditor", { workspace = "2 silent" })

    -- hl.exec_cmd("fcitx5 -d")  -- disabled: fcitx5 not installed (CJK input). Install fcitx5 + fcitx5-configtool to re-enable.
end)
