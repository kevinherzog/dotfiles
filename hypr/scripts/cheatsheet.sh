#!/usr/bin/env bash
# Toggle the desktop cheatsheet in a dedicated floating Zen window.
# Same key opens it (centered, floating) and closes it. Tracks the exact
# window it spawned (state file) so it never closes your main browser.

FILE="file://$HOME/.local/share/desktop-reference.html"
STATE="/tmp/hypr-cheatsheet.addr"

dr_addrs(){
  hyprctl clients -j | python3 -c 'import json,sys
[print(c["address"]) for c in json.load(sys.stdin) if "Desktop Reference" in c.get("title","")]'
}

# ---- toggle OFF: close the window we opened, if it is still there ----
if [ -f "$STATE" ]; then
  addr="$(cat "$STATE")"
  if dr_addrs | grep -qx "$addr"; then
    hyprctl dispatch closewindow "address:$addr"
    rm -f "$STATE"
    exit 0
  fi
  rm -f "$STATE"
fi

# ---- toggle ON: open a dedicated window, then float + center it ----
before="$(dr_addrs)"
zen-browser --new-window "$FILE" >/dev/null 2>&1 &

for _ in $(seq 1 80); do
  sleep 0.1
  new=""
  for a in $(dr_addrs); do
    case "$before" in *"$a"*) : ;; *) new="$a"; break ;; esac
  done
  [ -n "$new" ] || continue
  echo "$new" > "$STATE"
  hyprctl dispatch setfloating "address:$new"
  hyprctl dispatch resizewindowpixel "exact 1060 840,address:$new"
  hyprctl dispatch focuswindow "address:$new"
  hyprctl dispatch centerwindow
  break
done
