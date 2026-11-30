#!/usr/bin/env bash
# Waybar custom module: Unraid health. Consumes ~/.local/bin/unraid.sh.
# Colour (class): up=green (protected), warn=yellow (parity check), down=red
# (degraded or offline). Falls back to ping up/down until SSH is set up.
ICON="󰒋"   # nf-md-server
~/.local/bin/unraid.sh | jq -c --arg icon "$ICON" '
	if (.ssh | not) then
		(if .reachable
			then {text:($icon+" up"), class:"up",   tooltip:"Unraid: online (ping)\nAdd an SSH key for full status"}
			else {text:$icon,          class:"down", tooltip:"Unraid: OFFLINE"} end)
	else
		(.array.healthy) as $ok  |
		(.parity.active) as $par |
		(.usage.pctnum)  as $u   |
		(if ($ok|not) then "down" elif ($par or $u >= 90) then "warn" else "up" end) as $cls |
		([
			"Unraid — " + .array.state
				+ (if $ok then " · healthy" else " · ⚠ DEGRADED" end)
				+ (if .array.parityPresent then "" else " · no parity" end),
			"Usage: " + .usage.pct + " (" + .usage.used + " / " + .usage.size + ")"
				+ (if $u >= 90 then "  ⚠" else "" end),
			(if $par then "Parity " + .parity.action + ": " + (.parity.pct|tostring) + "%" else empty end),
			"Docker: " + (.docker.running|tostring) + "/" + (.docker.total|tostring) + " running",
			(.disks | map(select(.status | test("DSBL|INVALID"))) as $bad
				| if ($bad|length) > 0 then "⚠ " + ($bad|map(.name)|join(", ")) + " failed" else empty end),
			"Uptime: " + .uptime
		] | join("\n")) as $tt |
		{text:($icon + " " + .usage.pct), class:$cls, tooltip:$tt}
	end'
