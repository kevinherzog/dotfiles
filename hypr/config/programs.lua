-- Default programs, used by keybinds.lua and autostart.lua.
return {
    terminal    = "ghostty",
    filemanager = "dolphin",
    launcher    = "rofi -show drun",
    idle        = "swayidle -w timeout 300 'hyprlock' before-sleep 'hyprlock'",

    -- Screenshots
    shot_region = "grimblast copy area",
    shot_window = "grimblast copy active",
    shot_screen = "grimblast copy output",
}
