#!/usr/bin/env bash
# Collect Unraid status over SSH → normalized JSON (for Waybar + eww).
# - Reads Unraid's cached /var/local/emhttp/*.ini (does NOT spin up disks).
# - If SSH isn't set up yet, falls back to a plain ping reachability check,
#   so the consumers still show up/down until you add your key.
#
# Test without SSH:  UNRAID_RAW_FILE=sample.txt ~/.local/bin/unraid.sh
set -uo pipefail
HOST="${UNRAID_HOST:-tower.local}"
SSH_OPTS=(-o BatchMode=yes -o ConnectTimeout=3 -o StrictHostKeyChecking=accept-new)

emit_ping() {
	local r=false
	ping -c1 -W1 "$HOST" >/dev/null 2>&1 && r=true
	# Full skeleton (nulls/placeholders) so eww never hits a missing field.
	jq -cn --argjson r "$r" '{
		ssh:false, reachable:$r,
		array:  {state:(if $r then "reachable" else "OFFLINE" end), healthy:$r, failed:0, parityPresent:false, disabled:0, invalid:0, missing:0},
		parity: {active:false, action:"", pct:0},
		usage:  {pct:"—", pctnum:0, used:"—", size:"—"},
		docker: {running:0, total:0},
		uptime: "—",
		disks:  []
	}'
}

# The remote gathering (one SSH round-trip). Markers delimit sections.
read -r -d '' REMOTE <<'EOS' || true
echo "@@VAR@@";    cat /var/local/emhttp/var.ini 2>/dev/null
echo "@@DISKS@@";  cat /var/local/emhttp/disks.ini 2>/dev/null
echo "@@DF@@";     df -Ph /mnt/user 2>/dev/null | awk 'NR==2{print $5" "$3" "$2}'
echo "@@DOCKER@@"; echo "$(docker ps -q 2>/dev/null | wc -l) $(docker ps -aq 2>/dev/null | wc -l)"
echo "@@UP@@";     uptime
EOS

if [[ -n "${UNRAID_RAW_FILE:-}" ]]; then
	raw=$(cat "$UNRAID_RAW_FILE")                       # test hook
else
	raw=$(ssh "${SSH_OPTS[@]}" "root@$HOST" "$REMOTE" 2>/dev/null) || { emit_ping; exit 0; }
fi
[[ -z "$raw" ]] && { emit_ping; exit 0; }

# --- helpers -----------------------------------------------------------
sec() { awk -v s="@@$1@@" -v e="@@$2@@" '$0==e{f=0} f{print} $0==s{f=1}' <<<"$raw"; }
var=$(sec VAR DISKS); disks=$(sec DISKS DF); df=$(sec DF DOCKER); docker=$(sec DOCKER UP); up=$(sec UP END)
gv() { sed -nE "s/^$1=\"?([^\"]*)\"?.*/\1/p" <<<"$var" | head -1; }

# --- array health ------------------------------------------------------
state=$(gv mdState); state=${state:-UNKNOWN}
disabled=$(gv mdNumDisabled); invalid=$(gv mdNumInvalid); missing=$(gv mdNumMissing)
disabled=${disabled:-0}; invalid=${invalid:-0}; missing=${missing:-0}
# NB: health is derived in jq below from *present* disks, not these counts —
# empty parity/data slots (DISK_NP*) inflate mdNumDisabled/Invalid.

# --- parity / resync ---------------------------------------------------
action=$(gv mdResyncAction); pos=$(gv mdResyncPos); size=$(gv mdResyncSize)
pos=${pos:-0}; size=${size:-0}
p_active=false; p_pct=0
if [[ -n "$action" ]] && (( pos > 0 )) && (( size > 0 )); then
	p_active=true; p_pct=$(( pos * 100 / size ))
fi

# --- usage / docker ----------------------------------------------------
read -r df_pct df_used df_size <<<"$df"
read -r d_run d_tot <<<"$docker"
df_pct=${df_pct:-?}; df_used=${df_used:-?}; df_size=${df_size:-?}; d_run=${d_run:-0}; d_tot=${d_tot:-0}
df_pctnum=${df_pct%\%}; [[ "$df_pctnum" =~ ^[0-9]+$ ]] || df_pctnum=0
uptime_pretty=$(sed -E 's/.*up +([^,]+(, *[0-9]+:[0-9]+)?).*load.*/\1/' <<<"$up" | head -1)

# --- per-disk (name/temp/status/errors), generic INI-section parse -----
disksJson=$(awk '
	/^\[/ { if(name!=""){ printf "%s{\"name\":\"%s\",\"temp\":\"%s\",\"status\":\"%s\",\"errors\":\"%s\"}", sep,name,temp,status,err; sep="," }
	        name=temp=status=err=""; next }
	/=/ { line=$0; k=line; sub(/=.*/,"",k); v=line; sub(/^[^=]*=/,"",v); gsub(/"/,"",v);
	      if(k=="name")name=v; else if(k=="temp")temp=v; else if(k=="status")status=v; else if(k=="numErrors")err=v }
	END { if(name!=""){ printf "%s{\"name\":\"%s\",\"temp\":\"%s\",\"status\":\"%s\",\"errors\":\"%s\"}", sep,name,temp,status,err } }
' <<<"$disks")

jq -cn \
	--arg state "$state" \
	--argjson disabled "$disabled" --argjson invalid "$invalid" --argjson missing "$missing" \
	--argjson p_active "$p_active" --arg p_action "$action" --argjson p_pct "$p_pct" \
	--arg df_pct "$df_pct" --argjson df_pctnum "$df_pctnum" --arg df_used "$df_used" --arg df_size "$df_size" \
	--argjson d_run "$d_run" --argjson d_tot "$d_tot" --arg up "$uptime_pretty" \
	--argjson alldisks "[${disksJson}]" '
	# Keep only physically-present disks (drop empty DISK_NP* slots and the USB flash).
	( $alldisks | map(select((.status | test("NP") | not) and .name != "flash")) ) as $present |
	# A real failure = a present disk that is disabled/invalid.
	( $present | map(select(.status | test("DSBL|INVALID"))) ) as $failed |
	{
		ssh: true, reachable: true,
		array: {
			state: $state,
			healthy: ($state == "STARTED" and ($failed | length) == 0),
			failed: ($failed | length),
			parityPresent: (($alldisks | map(select((.name | startswith("parity")) and (.status | test("NP") | not))) | length) > 0),
			disabled: $disabled, invalid: $invalid, missing: $missing
		},
		parity: {active:$p_active, action:$p_action, pct:$p_pct},
		usage: {pct:$df_pct, pctnum:$df_pctnum, used:$df_used, size:$df_size},
		docker: {running:$d_run, total:$d_tot},
		uptime: $up,
		disks: $present
	}'
