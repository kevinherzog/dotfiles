#!/usr/bin/env bash
# Flip a checkbox on a given line of the master TODO.md ( - [ ]  ↔  - [x] ).
set -euo pipefail
[ -f "$HOME/.config/dots-private/private.env" ] && . "$HOME/.config/dots-private/private.env"
FILE="${TODO_FILE:-$HOME/.local/share/todo.md}"
LINE="${1:?usage: todo-toggle.sh <line-number>}"
cur="$(sed -n "${LINE}p" "$FILE")"
if [[ "$cur" == *"- [ ]"* ]]; then
  sed -i "${LINE}s/- \[ \]/- [x]/" "$FILE"
elif [[ "$cur" == *"- [x]"* || "$cur" == *"- [X]"* ]]; then
  sed -i "${LINE}s/- \[[xX]\]/- [ ]/" "$FILE"
fi
