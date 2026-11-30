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

## Hyprland

`hypr/` is a Hyprland **0.57+** Lua config (older versions can't read it). It is not linked by
`link.sh`; copy or symlink it to `~/.config/hypr`. Set your own screens in `hypr/config/monitors.lua`
and your own wallpaper in `hypr/config/autostart.lua` and `hypr/hyprlock.conf`.
