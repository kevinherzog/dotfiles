#Requires AutoHotkey v2.0
#SingleInstance Force

; Quake-style toggle for WezTerm.
; Ctrl+Shift+T: launch if not running, focus if hidden/background, minimize if focused.
; AHK captures the combo at a low level, so it doesn't trigger US-International's AltGr
; and wins over the focused app (won't reopen browser tabs).

WEZTERM := "C:\Program Files\WezTerm\wezterm-gui.exe"

^+t:: {
    winTitle := "ahk_exe wezterm-gui.exe"
    if WinExist(winTitle) {
        if WinActive(winTitle)
            WinMinimize(winTitle)
        else {
            WinRestore(winTitle)
            WinActivate(winTitle)
        }
    } else {
        Run('"' WEZTERM '"')
    }
}
