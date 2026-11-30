#!/usr/bin/env bash
# Power control for the Unraid server (for the eww dashboard).
#
#   unraid-power.sh reboot | shutdown | wake
#
# Safety: reboot/shutdown refuse while a parity check or rebuild is running.
# Interrupting a check costs hours; interrupting a rebuild can cost data.
# Override deliberately with FORCE=1.
#
# Wake sends a Wake-on-LAN magic packet. That only works if the NIC had WoL
# armed before it powered off — see the ethtool line in /boot/config/go.
set -uo pipefail

[ -f "$HOME/.config/dots-private/private.env" ] && . "$HOME/.config/dots-private/private.env"
HOST="${UNRAID_HOST:-tower.local}"
MAC="${UNRAID_MAC:-}"
BCAST="${UNRAID_BCAST:-255.255.255.255}"
SSH_OPTS=(-o BatchMode=yes -o ConnectTimeout=4 -o StrictHostKeyChecking=accept-new)

note() { command -v notify-send >/dev/null && notify-send -a Unraid "Unraid" "$1"; echo "$1"; }
die()  { note "$1"; exit 1; }

# Magic packet: 6x 0xFF then the MAC repeated 16 times, UDP broadcast to :9.
wake() {
	[ -n "$MAC" ] || die "Set UNRAID_MAC in ~/.config/dots-private/private.env first."
	python3 - "$MAC" "$BCAST" <<'PY' || die "Wake failed."
import socket, sys
mac = sys.argv[1].replace(":", "").replace("-", "")
pkt = b"\xff" * 6 + bytes.fromhex(mac) * 16
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
s.setsockopt(socket.SOL_SOCKET, socket.SO_BROADCAST, 1)
for port in (9, 7):
    s.sendto(pkt, (sys.argv[2], port))
PY
	note "Magic packet sent to $MAC."
}

# Ask the server whether a parity op is in flight, straight from emhttp's cache.
parity_busy() {
	local out
	out=$(ssh "${SSH_OPTS[@]}" "root@$HOST" \
		'sed -nE "s/^(mdResyncPos|mdResyncSize|mdResyncAction)=\"?([^\"]*)\"?.*/\1 \2/p" /var/local/emhttp/var.ini' 2>/dev/null) || return 1
	local pos size
	pos=$(awk '$1=="mdResyncPos"{print $2}'  <<<"$out")
	size=$(awk '$1=="mdResyncSize"{print $2}' <<<"$out")
	[[ "${pos:-0}" =~ ^[0-9]+$ && "${size:-0}" =~ ^[0-9]+$ ]] || return 1
	(( pos > 0 && size > 0 ))
}

# Is the NIC armed for magic-packet wake right now? Currently unused — see the
# note in power(). Keep it: it becomes the right guard once the BIOS allows WoL.
wol_armed() {
	local w
	w=$(ssh "${SSH_OPTS[@]}" "root@$HOST" '/usr/sbin/ethtool eth0 2>/dev/null | awk "/^\\s*Wake-on:/{print \$2}"' 2>/dev/null) || return 1
	[[ "$w" == *g* ]]
}

power() {                                   # $1 = reboot|halt, $2 = human label
	ssh "${SSH_OPTS[@]}" "root@$HOST" true 2>/dev/null || die "Server not reachable over SSH."
	if [[ "${FORCE:-0}" != "1" ]] && parity_busy; then
		die "Parity operation running — refusing to $2. Set FORCE=1 to override."
	fi
	# NB: deliberately no Wake-on-LAN guard here. The NIC *is* armed (wol g), but
	# the board ignores magic packets until ErP Ready is disabled in the BIOS — so
	# checking the flag would only give false confidence. A power-off is currently
	# one-way; say so plainly instead.
	# The connection dies with the server, so a non-zero exit here is expected.
	ssh "${SSH_OPTS[@]}" "root@$HOST" "/sbin/shutdown $1 now" >/dev/null 2>&1
	if [[ "$1" == "-h" ]]; then
		note "Unraid is shutting down. It can only be powered back on at the machine."
	else
		note "Unraid is rebooting."
	fi
}

case "${1:-}" in
	reboot)   power -r "reboot"   ;;
	shutdown) power -h "shutdown" ;;
	wake)     wake                ;;
	*) echo "usage: ${0##*/} reboot|shutdown|wake" >&2; exit 2 ;;
esac
