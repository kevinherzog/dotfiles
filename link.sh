#!/usr/bin/env bash
# Symlink configs into place. Idempotent; backs up existing non-symlink files.
set -euo pipefail
DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

link() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    mv "$dst" "$dst.bak.$(date +%s)"
    echo "  backed up existing $dst"
  fi
  ln -sfn "$src" "$dst"
  echo "  linked $dst -> $src"
}

echo "==> Linking Linux/WSL configs"
link "$DOTFILES/zsh/.zshrc"             "$HOME/.zshrc"
link "$DOTFILES/starship/starship.toml" "$HOME/.config/starship.toml"
link "$DOTFILES/nvim"                   "$HOME/.config/nvim"

# Under WSL, also push the Windows-side configs (WezTerm reads the Windows filesystem).
if grep -qi microsoft /proc/version 2>/dev/null; then
  WINHOME="$(wslpath "$(cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r')" 2>/dev/null || true)"
  if [ -n "${WINHOME:-}" ] && [ -d "$WINHOME" ]; then
    echo "==> Copying WezTerm + Starship to Windows ($WINHOME/.config)"
    mkdir -p "$WINHOME/.config/wezterm"
    cp "$DOTFILES/wezterm/wezterm.lua" "$WINHOME/.config/wezterm/wezterm.lua"
    [ -f "$DOTFILES/wezterm/bg-blurred.png" ] && cp "$DOTFILES/wezterm/bg-blurred.png" "$WINHOME/.config/wezterm/bg-blurred.png"
    cp "$DOTFILES/starship/starship.toml" "$WINHOME/.config/starship.toml"
  fi
fi

echo "Done. Restart your shell and WezTerm."
