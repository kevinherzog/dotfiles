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
    hyprctl dispatch "hl.dsp.window.close({ window = 'address:$addr' })"
    rm -f "$STATE"
    exit 0
  fi
  rm -f "$STATE"
fi

# ---- toggle ON: open a dedicated window, then float + center it ----
before="$(dr_addrs)"
ws="$(hyprctl activeworkspace -j | jq -r .id)"
zen-browser --new-window "$FILE" >/dev/null 2>&1 &

for _ in $(seq 1 80); do
  sleep 0.1
  new=""
  for a in $(dr_addrs); do
    case "$before" in *"$a"*) : ;; *) new="$a"; break ;; esac
  done
  [ -n "$new" ] || continue
  echo "$new" > "$STATE"
  hyprctl dispatch "hl.dsp.window.move({ workspace = $ws, follow = false, window = 'address:$new' })"
  hyprctl dispatch "hl.dsp.window.float({ action = 'enable', window = 'address:$new' })"
  hyprctl dispatch "hl.dsp.window.resize({ x = 1060, y = 840, window = 'address:$new' })"
  hyprctl dispatch "hl.dsp.focus({ window = 'address:$new' })"
  hyprctl dispatch "hl.dsp.window.center({ window = 'address:$new' })"
  break
done
