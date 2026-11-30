#!/usr/bin/env bash
# Rebuild the CachyOS/Arch + Hyprland desktop. Run as your normal user. Safe to run again.
#   ./restore.sh                       packages, configs, services
#   ./restore.sh --all                 also every other app from arch/packages-all.txt
#   ./restore.sh --nvidia              also the NVIDIA 580xx driver (GTX 10-series)
#   ./restore.sh --private FILE.tar.gz keys, station IDs and wallpapers made by private-backup.sh
#   ./restore.sh --links-only          only configs        ./restore.sh --dry-run   change nothing
set -euo pipefail
D="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY=0 PKG=1 ALL=0 NV=0 PRIV=""
while [ $# -gt 0 ]; do case "$1" in
  --dry-run) DRY=1;; --links-only) PKG=0;; --all) ALL=1;; --nvidia) NV=1;;
  --private) PRIV="${2:?--private needs a file}"; shift;;
  *) sed -n '2,8p' "$0"; exit 2;; esac; shift; done
[ "$(id -u)" != 0 ] || { echo "Run as your normal user, not root."; exit 1; }
[ -z "$PRIV" ] || [ -f "$PRIV" ] || { echo "Not found: $PRIV"; exit 1; }
BAK="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
run() { if [ $DRY = 1 ]; then echo "  would: $*"; else "$@"; fi; }
link() {
  local s="$D/$1" t="$HOME/$2"
  [ -e "$s" ] || { echo "  missing in repo: $1"; return 1; }
  [ "$(readlink -f "$t" 2>/dev/null)" = "$(readlink -f "$s")" ] && return 0
  if [ -e "$t" ] || [ -L "$t" ]; then
    run mkdir -p "$BAK/$(dirname "$2")"; run mv "$t" "$BAK/$2"; [ $DRY = 1 ] || echo "  backed up ~/$2"
  fi
  run mkdir -p "$(dirname "$t")"; run ln -s "$s" "$t"; [ $DRY = 1 ] || echo "  linked ~/$2"
}
install_list() { # only names the repos still have, so one renamed package can't stop everything
  local have want missing
  have=$(pacman -Slq | sort -u); want=$(grep -vE '^(#|$)' "$@" -h | sort -u)
  missing=$(comm -13 <(echo "$have") <(echo "$want"))
  [ -z "$missing" ] || echo "  not in the repos, skipped: $(echo $missing)"
  # shellcheck disable=SC2046
  run sudo pacman -S --needed --noconfirm $(comm -12 <(echo "$have") <(echo "$want"))
}
if [ $PKG = 1 ]; then
  command -v pacman >/dev/null || { echo "This needs Arch/CachyOS. On Debian/WSL use bootstrap.sh + link.sh."; exit 1; }
  echo "==> Packages"
  run sudo pacman -Syu --noconfirm
  L=("$D/arch/packages-desktop.txt"); [ $ALL = 0 ] || L+=("$D/arch/packages-all.txt"); [ $NV = 0 ] || L+=("$D/arch/packages-nvidia-580xx.txt")
  install_list "${L[@]}"
  if command -v paru >/dev/null; then
    while read -r p; do run paru -S --needed --noconfirm "$p" || echo "  AUR package failed: $p"; done < "$D/arch/packages-aur.txt"
  else echo "  paru not found, AUR packages skipped: $(tr '\n' ' ' < "$D/arch/packages-aur.txt")"; fi
fi
echo "==> Configs"
for c in hypr waybar rofi mako ghostty eww nvim zellij yazi atuin jj; do link "$c" ".config/$c"; done
link tmux/tmux.conf .config/tmux/tmux.conf
link btop/btop.conf .config/btop/btop.conf
link starship/starship.toml .config/starship.toml
link zed/settings.json .config/zed/settings.json
link zsh/tools.zsh .config/zsh/tools.zsh
link zsh/.zshrc.arch .zshrc
link gtk-3.0/settings.ini .config/gtk-3.0/settings.ini
link kde/EverforestDark.colors .local/share/color-schemes/EverforestDark.colors
for b in unraid.sh unraid-power.sh todo todo-json.sh todo-toggle.sh; do link "bin/$b" ".local/bin/$b"; done
if [ -n "$PRIV" ]; then
  echo "==> Private files"
  if tar -tzf "$PRIV" | grep -qE '(^/|(^|/)\.\.(/|$))'; then echo "  unsafe paths in $PRIV, skipped"; exit 1; fi
  run tar -xzf "$PRIV" -C "$HOME" --backup=numbered
  run chmod 700 "$HOME/.config/dots-private"; run chmod 600 "$HOME/.config/dots-private/private.env"
fi
if [ $PKG = 1 ]; then
  echo "==> Services and theme"
  run sudo systemctl enable NetworkManager avahi-daemon
  # only take over the login screen if no other display manager owns it
  if [ ! -e /etc/systemd/system/display-manager.service ]; then run sudo systemctl enable sddm; fi
  if [ -d /usr/share/sddm/themes/sddm-astronaut-theme ] && ! grep -qs astronaut /etc/sddm.conf.d/*.conf; then
    run sudo mkdir -p /etc/sddm.conf.d
    run sudo sh -c 'printf "[Theme]\nCurrent=sddm-astronaut-theme\n" > /etc/sddm.conf.d/10-dotfiles-theme.conf'
  fi
  if [ "$(getent passwd "$USER" | cut -d: -f7)" != "$(command -v zsh || echo zsh)" ]; then run chsh -s "$(command -v zsh || echo /usr/bin/zsh)" || true; fi
  if command -v plasma-apply-colorscheme >/dev/null; then run plasma-apply-colorscheme EverforestDark || true; fi
fi
if [ $DRY = 0 ] && command -v Hyprland >/dev/null; then
  echo "==> Hyprland config check"
  Hyprland --verify-config -c "$HOME/.config/hypr/hyprland.lua" 2>&1 | sed -n '/parsing result/,$p' || true
fi
[ ! -d "$BAK" ] || echo "Your old files: $BAK"
[ -f "$HOME/.config/dots-private/private.env" ] || echo "No private file yet: fuel prices, server wake and wallpaper need it (see README)."
echo "Done. Log out and choose Hyprland."
