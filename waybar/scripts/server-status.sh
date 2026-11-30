#!/usr/bin/env bash
# Waybar custom module: is my server reachable? (ICMP ping)
# Emits JSON: {"text","class":"up|down","tooltip"} — class drives the colour.
HOST="tower.local"
ICON="󰒋"   # nf-md-server

if out=$(ping -c1 -W1 "$HOST" 2>/dev/null); then
	rtt=$(grep -oP 'time=\K[0-9.]+' <<<"$out" | head -1)
	tt=$(printf 'Server %s\nonline — %s ms' "$HOST" "${rtt:-?}")
	jq -cn --arg text "$ICON" --arg tt "$tt" '{text:$text, class:"up", tooltip:$tt}'
else
	tt=$(printf 'Server %s\nOFFLINE' "$HOST")
	jq -cn --arg text "$ICON" --arg tt "$tt" '{text:$text, class:"down", tooltip:$tt}'
fi
