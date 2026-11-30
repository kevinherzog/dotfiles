#!/usr/bin/env bash
# MacBook: same terminal, shell, editor and tools as Linux. Safe to run again.
#   ./mac/restore.sh [--links-only] [--dry-run]
set -euo pipefail
D="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; DRY=0; PKG=1
for a in "$@"; do case "$a" in --dry-run) DRY=1;; --links-only) PKG=0;; *) sed -n '2,3p' "$0"; exit 2;; esac; done
[ "$(uname)" = Darwin ] || [ "${DOTFILES_TEST:-}" = 1 ] || { echo "This is for macOS. On Arch use ./restore.sh"; exit 1; }
BAK="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
run() { if [ "$DRY" = 1 ]; then echo "  would: $*"; else "$@"; fi; }
link() {
  local s="$D/$1" t="$HOME/$2"
  [ -e "$s" ] || { echo "  missing in repo: $1"; return 1; }
  [ "$(readlink "$t" 2>/dev/null || true)" = "$s" ] && return 0
  if [ -e "$t" ] || [ -L "$t" ]; then run mkdir -p "$(dirname "$BAK/$2")"; run mv "$t" "$BAK/$2"; echo "  backed up ~/$2"; fi
  run mkdir -p "$(dirname "$t")"; run ln -s "$s" "$t"; [ "$DRY" = 1 ] || echo "  linked ~/$2"
}
if [ "$PKG" = 1 ]; then
  command -v brew >/dev/null || { echo "Install Homebrew first: https://brew.sh"; exit 1; }
  run brew bundle --file="$D/mac/Brewfile"
fi
for c in nvim zellij yazi atuin jj; do link "$c" ".config/$c"; done
link ghostty/config .config/ghostty/config
link mac/ghostty-local .config/ghostty/local
link zed/settings.json .config/zed/settings.json
link starship/starship.toml .config/starship.toml
link btop/btop.conf .config/btop/btop.conf
link zsh/tools.zsh .config/zsh/tools.zsh
link zsh/.zshrc.arch .zshrc
echo "Done. Open Ghostty."
