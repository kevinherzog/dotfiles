#!/usr/bin/env bash
# Poll Tankerkönig for a few stations and print a JSON array for eww.
# Data source: Tankerkönig / MTS-K, licensed CC BY 4.0 — attribution is shown
# in the widget and is required by the license.
#
# Tankerkönig rules we respect here:
#   • poll no more often than every 5 minutes (set in eww.yuck)
#   • use prices.php (this endpoint) for repeated polling of known stations
set -euo pipefail
export LC_NUMERIC=C   # force '.' as decimal separator for printf

# ─── CONFIG ─────────────────────────────────────────────────────────────
# Load the key from the local .env (git-ignored) unless already in the env.
[ -f "$HOME/.config/dots-private/private.env" ] && . "$HOME/.config/dots-private/private.env"
APIKEY="${TANKERKOENIG_APIKEY:-YOUR-API-KEY-HERE}"

# Your stations as  "Display name|station-uuid".
# Run ./find-stations.sh <lat> <lng> to discover the UUIDs, then paste them.
STATIONS=("${FUEL_STATIONS[@]:-Setup|00000000-0000-0000-0000-000000000001}")
# ────────────────────────────────────────────────────────────────────────

api_base="https://creativecommons.tankerkoenig.de/json"

# If it's still unconfigured, show a friendly setup card instead of erroring.
if [[ "$APIKEY" == "YOUR-API-KEY-HERE" || "${STATIONS[0]}" == *"0000-0000-000000000001"* ]]; then
	jq -cn '[{name:"⚙ Setup needed", status:"edit fuel-prices.sh", e5:"", e10:"", diesel:""}]'
	exit 0
fi

# Build the comma-separated id list for a single prices.php request.
ids=""
for s in "${STATIONS[@]}"; do ids+="${s#*|},"; done
ids="${ids%,}"

resp=$(curl -fsS --max-time 10 "${api_base}/prices.php?ids=${ids}&apikey=${APIKEY}" 2>/dev/null || echo '{"ok":false}')

# API rejected the request (bad key, over quota, down): show the reason.
if [[ "$(jq -r '.ok // false' <<<"$resp")" != "true" ]]; then
	msg=$(jq -r '.message // "API request failed"' <<<"$resp")
	jq -cn --arg m "$msg" '[{name:"⚠ Tankerkönig", status:$m, e5:"", e10:"", diesel:""}]'
	exit 0
fi

# Format a price to 3 decimals, or "" when unavailable (closed / missing).
fmt() {
	local v="$1"
	[[ -z "$v" || "$v" == "null" || "$v" == "false" ]] && { echo ""; return; }
	printf "%.3f" "$v"
}

out="[]"
for s in "${STATIONS[@]}"; do
	name="${s%%|*}"
	id="${s#*|}"
	st=$(jq -r --arg id "$id" '.prices[$id].status // "not found"' <<<"$resp")
	e5=$(fmt "$(jq -r --arg id "$id" '.prices[$id].e5 // empty'     <<<"$resp")")
	e10=$(fmt "$(jq -r --arg id "$id" '.prices[$id].e10 // empty'    <<<"$resp")")
	diesel=$(fmt "$(jq -r --arg id "$id" '.prices[$id].diesel // empty' <<<"$resp")")
	out=$(jq -c \
		--arg name "$name" --arg status "$st" \
		--arg e5 "$e5" --arg e10 "$e10" --arg diesel "$diesel" \
		'. += [{name:$name, status:$status, e5:$e5, e10:$e10, diesel:$diesel}]' <<<"$out")
done

# Mark the cheapest station per fuel type so the UI can highlight it.
out=$(jq -c '
	(map(.e5     | select(. != "") | tonumber) | min) as $me5  |
	(map(.e10    | select(. != "") | tonumber) | min) as $me10 |
	(map(.diesel | select(. != "") | tonumber) | min) as $md   |
	map(. + {
		e5_best:     (.e5     != "" and (.e5     | tonumber) == $me5),
		e10_best:    (.e10    != "" and (.e10    | tonumber) == $me10),
		diesel_best: (.diesel != "" and (.diesel | tonumber) == $md)
	})' <<<"$out")

# Append this poll to a history log (one row per station) for trend tracking.
history_file="${TANKERKOENIG_HISTORY:-$HOME/.local/share/fuel-widget/history.csv}"
mkdir -p "$(dirname "$history_file")"; [[ -f "$history_file" ]] || echo "timestamp,station,e5,e10,diesel" > "$history_file"
ts=$(date -Iseconds)
jq -r --arg ts "$ts" '.[] | [$ts, .name, .e5, .e10, .diesel] | @csv' <<<"$out" >> "$history_file"

echo "$out"
