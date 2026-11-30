#!/usr/bin/env bash
# Pack the things that must NOT be in this public repo: API key, station IDs, server MAC, wallpapers, fuel history.
# The archive is not encrypted. Keep it private (Tower, USB stick, password manager).
set -euo pipefail
O="${1:-$HOME/dots-private-$(date +%F).tar.gz}"
[ ! -e "$O" ] || { echo "Already exists: $O"; exit 1; }
cd "$HOME"; L=()
for f in .config/dots-private/private.env Pictures/Wallpapers .local/share/fuel-widget/history.csv .local/share/desktop-reference.html; do
  if [ -e "$f" ]; then L+=("$f"); else echo "  not here, skipped: ~/$f"; fi
done
[ ${#L[@]} -gt 0 ] || { echo "Nothing to pack."; exit 1; }
(umask 077; tar -czf "$O" "${L[@]}"); tar -tzf "$O" >/dev/null && echo "Wrote $O ($(du -h "$O" | cut -f1))"
