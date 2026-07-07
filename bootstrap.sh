#!/usr/bin/env bash
# Fresh-machine toolchain install (Debian/Ubuntu/WSL). Run as your normal user (needs sudo):
#   ./bootstrap.sh
set -euo pipefail

echo "==> apt packages"
sudo apt-get update -y
sudo apt-get install -y \
  zsh git curl wget unzip tar build-essential \
  ripgrep fd-find bat fzf \
  zsh-autosuggestions zsh-syntax-highlighting dos2unix

echo "==> Neovim (latest stable tarball -> /opt/nvim)"
ARCH="$(uname -m)"
TARBALL="nvim-linux-${ARCH}.tar.gz"
cd /tmp
curl -fL -o "$TARBALL" "https://github.com/neovim/neovim/releases/latest/download/${TARBALL}" || {
  TARBALL="nvim-linux64.tar.gz"
  curl -fL -o "$TARBALL" "https://github.com/neovim/neovim/releases/latest/download/${TARBALL}"
}
sudo rm -rf /opt/nvim && sudo mkdir -p /opt/nvim
sudo tar -xzf "$TARBALL" -C /opt/nvim --strip-components=1
sudo ln -sf /opt/nvim/bin/nvim /usr/local/bin/nvim

echo "==> Starship"
curl -fsSL https://starship.rs/install.sh | sudo sh -s -- --yes >/dev/null

echo "==> lazygit"
cd /tmp
LG_VER="$(curl -fsSL https://api.github.com/repos/jesseduffield/lazygit/releases/latest | grep -Po '"tag_name": *"v\K[^"]*')"
curl -fL -o lazygit.tar.gz "https://github.com/jesseduffield/lazygit/releases/latest/download/lazygit_${LG_VER}_Linux_x86_64.tar.gz"
tar -xzf lazygit.tar.gz lazygit && sudo install -m0755 lazygit /usr/local/bin/lazygit && rm -f lazygit lazygit.tar.gz

echo "==> GitHub CLI (gh)"
GH_VER="$(curl -fsSL https://api.github.com/repos/cli/cli/releases/latest | grep -Po '"tag_name": *"v\K[^"]*')"
curl -fL -o /tmp/gh.tgz "https://github.com/cli/cli/releases/latest/download/gh_${GH_VER}_linux_amd64.tar.gz"
tar -xzf /tmp/gh.tgz -C /tmp
sudo install -m0755 "/tmp/gh_${GH_VER}_linux_amd64/bin/gh" /usr/local/bin/gh
rm -rf /tmp/gh.tgz "/tmp/gh_${GH_VER}_linux_amd64"

if grep -qi microsoft /proc/version 2>/dev/null; then
  echo "==> win32yank (WSL clipboard bridge)"
  cd /tmp
  curl -fL -o win32yank.zip https://github.com/equalsraf/win32yank/releases/latest/download/win32yank-x64.zip
  mkdir -p w32y && unzip -o win32yank.zip win32yank.exe -d w32y
  sudo install -m0755 w32y/win32yank.exe /usr/local/bin/win32yank.exe
  rm -rf win32yank.zip w32y
fi

echo "==> nvm + Node LTS"
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] || curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
. "$NVM_DIR/nvm.sh"
nvm install --lts
nvm alias default "lts/*"

echo "==> Bun + global Biome"
curl -fsSL https://bun.sh/install | bash
npm install -g @biomejs/biome || true

echo "==> Default shell -> zsh"
if [ "$(basename "${SHELL:-}")" != "zsh" ]; then
  sudo chsh -s "$(command -v zsh)" "$USER" || echo "  (run manually: chsh -s $(command -v zsh))"
fi

echo ""
echo "Toolchain installed. Next:  ./link.sh   then open a new terminal and run: nvim"
