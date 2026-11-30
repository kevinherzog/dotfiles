# dotfiles

My cross-platform dev environment: **WezTerm** + **Neovim (LazyVim)** + **zsh** + **Starship**,
targeting **WSL/Ubuntu** on Windows (and any Debian-based Linux).

## What's inside

```
dotfiles/
├── bootstrap.sh          # fresh machine: install the toolchain (Debian/Ubuntu/WSL)
├── link.sh               # symlink configs into place (Linux/WSL); copies WezTerm to Windows
├── windows/bootstrap.ps1 # Windows: winget installs + Nerd Font + copy WezTerm/Starship
├── wezterm/              # wezterm.lua + bg-blurred.png background
├── starship/             # starship.toml (shared by zsh + PowerShell)
├── zsh/                  # .zshrc (lazy nvm, fast startup)
├── nvim/                 # full LazyVim config (init.lua, plugins, lazy-lock.json)
└── hypr/                 # Hyprland 0.57+ (Lua config) + hyprlock, Linux only
```

## Fresh setup at work

**On WSL / Linux:**
```bash
git clone https://github.com/<you>/dotfiles ~/dotfiles
cd ~/dotfiles
./bootstrap.sh      # installs zsh, Neovim, Starship, Node(nvm), Bun, Biome, lazygit, etc.
./link.sh           # symlinks ~/.zshrc, ~/.config/starship.toml, ~/.config/nvim
exec zsh            # or open a new terminal
nvim                # LazyVim installs plugins (pinned by lazy-lock.json)
```
Running `./link.sh` from inside WSL also **copies the WezTerm + Starship configs to your
Windows `%USERPROFILE%\.config`** automatically.

**On Windows (terminal apps + fonts):**
```powershell
# from the cloned repo, in PowerShell
./windows/bootstrap.ps1
```

## Notes
- `link.sh` backs up any existing config to `*.bak.<timestamp>` before symlinking.
- WezTerm launches your **default** WSL distro — set it with `wsl --set-default <name>`.
- `bg-blurred.png` background is from [scottmckendry/Windots](https://github.com/scottmckendry/Windots); swap in your own image of the same name to change it.
- Tune the background dimness in `wezterm/wezterm.lua` (`hsb.brightness` + veil `opacity`).

## Restore everything

### CachyOS / Arch (Hyprland desktop)
```bash
sudo pacman -S --needed git
git clone https://github.com/kevinherzog/dotfiles ~/Projects/dotfiles && cd ~/Projects/dotfiles
./restore.sh --private /path/to/dots-private.tar.gz                    # desktop
./restore.sh --all --nvidia --private /path/to/dots-private.tar.gz     # every app + GTX 10-series driver
```
`./restore.sh --dry-run` shows what it would do. Existing files go to `~/.dotfiles-backup/`. Configs are
symlinks into this repo, so keep it where it is.

### macOS (Apple Silicon)
Install [Homebrew](https://brew.sh), then:
```bash
git clone https://github.com/kevinherzog/dotfiles ~/Projects/dotfiles && ~/Projects/dotfiles/mac/restore.sh
```

### Windows 11 (look and feel, no window manager)
```powershell
winget install -e --id Git.Git      # then open a new PowerShell
git clone https://github.com/kevinherzog/dotfiles; cd dotfiles
powershell -ExecutionPolicy Bypass -File .\windows\setup-desktop.ps1 -Wallpaper C:\path\picture.jpg   # -Tft adds League/TFT
```
YASB bar, Flow Launcher, FancyZones and Everforest colours. `-Tiling` adds GlazeWM.
`windows/installer/make_autounattend.py` regenerates the answer file for a debloated install. It has no disk
settings (Setup asks where to install) and creates a local admin **without a password**, so set one.

### Not in this repo, on purpose
API key, station IDs, server MAC and wallpapers. `./private-backup.sh [file]` packs them **unencrypted**; keep the
result private. Format: `arch/private.env.example`. SSH keys, app logins and documents need their own backup.

## Hyprland

`hypr/` is a Hyprland **0.57+** Lua config (older versions can't read it). Set your own screens in
`hypr/config/monitors.lua` and your wallpaper in `hypr/config/autostart.lua` and `hypr/hyprlock.conf`.
