#!/usr/bin/env bash
# One-time helper: list fuel stations near a coordinate so you can copy their
# UUIDs into fuel-prices.sh.
#
# Usage:   ./find-stations.sh <lat> <lng> [radius_km]
# Example: ./find-stations.sh 48.1372 11.5756 2      # Munich center, 2 km
#
# Don't know your coordinates? Right-click your spot in Google/OpenStreetMap,
# or run:  curl -s "https://nominatim.openstreetmap.org/search?city=Munich&format=json" | jq '.[0]|{lat,lon}'
set -euo pipefail
[ -f "$HOME/.config/dots-private/private.env" ] && . "$HOME/.config/dots-private/private.env"
APIKEY="${TANKERKOENIG_APIKEY:-YOUR-API-KEY-HERE}"
lat="${1:?usage: find-stations.sh <lat> <lng> [radius_km]}"
lng="${2:?usage: find-stations.sh <lat> <lng> [radius_km]}"
rad="${3:-3}"

curl -fsS "https://creativecommons.tankerkoenig.de/json/list.php?lat=${lat}&lng=${lng}&rad=${rad}&sort=dist&type=all&apikey=${APIKEY}" \
	| jq -r '.stations[] | "• \(.name) — \(.brand)  [\(.dist) km]\n  \(.id)\n"'
