#!/usr/bin/env bash
# Searchable keybind cheatsheet, generated live from `hyprctl binds`.
# Always in sync with your config — no maintenance. First entry opens the
# full illustrated HTML reference.

HTML_ENTRY="󰋼  Open full illustrated reference (HTML)…"

list() {
  echo "$HTML_ENTRY"
  hyprctl binds -j | python3 -c '
import json,sys
names=[(64,"Super"),(8,"Alt"),(4,"Ctrl"),(1,"Shift")]
rows=[]
for x in json.load(sys.stdin):
    d=x.get("description","")
    if not d:
        continue
    m=x.get("modmask",0)
    mods=[n for bit,n in names if m & bit]
    key=x.get("key","")
    combo=" + ".join(mods+([key] if key else []))
    rows.append((combo,d))
w=max((len(c) for c,_ in rows), default=12)
seen=set()
for c,d in rows:
    line="%-*s   %s" % (w, c, d)
    if line in seen:
        continue
    seen.add(line)
    print(line)
'
}

sel="$(list | rofi -dmenu -i -p "󰌌 Keybinds" -theme ~/.config/rofi/everforest.rasi)"
case "$sel" in
  *"illustrated reference"*) ~/.config/hypr/scripts/cheatsheet.sh ;;
esac
