#!/usr/bin/env bash
# Minimal rofi power menu (Everforest-themed via the shared rofi theme).
chosen=$(printf ' Lock\n Logout\n Reboot\n Shutdown\n Suspend' \
  | rofi -dmenu -i -p "Power" -theme ~/.config/rofi/everforest.rasi)

case "${chosen## }" in
  Lock)     hyprlock ;;
  Logout)   hyprctl dispatch 'hl.dsp.exit()' ;;
  Reboot)   systemctl reboot ;;
  Shutdown) systemctl poweroff ;;
  Suspend)  systemctl suspend ;;
esac
