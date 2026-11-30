# Hyprland look and feel for Windows 11, no window manager: YASB (bar), Flow Launcher, PowerToys (FancyZones layouts), Everforest.
# -Tiling adds GlazeWM if you ever want it.
# Run in a normal (not admin) PowerShell from the repo root:
#   powershell -ExecutionPolicy Bypass -File .\windows\setup-desktop.ps1 [-Wallpaper C:\path\pic.jpg] [-Tft] [-Tiling] [-NoInstall]
# Existing configs are backed up. No AutoHotkey on purpose: it can upset Riot Vanguard.
param([string]$Wallpaper, [switch]$Tft, [switch]$Tiling, [switch]$NoInstall)
$ErrorActionPreference = "Stop"
$repo  = Split-Path -Parent $PSScriptRoot
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$failed = @()

if (-not $NoInstall) {
  $apps = "Git.Git","Microsoft.PowerToys","AmN.yasb","Flow-Launcher.Flow-Launcher","wez.wezterm","Starship.Starship","Zellij.Zellij","Discord.Discord","DEVCOM.JetBrainsMonoNerdFont"
  if ($Tiling) { $apps += "glzr-io.glazewm" }
  if ($Tft) { $apps += "RiotGames.LeagueOfLegends.EUW" }   # TFT is part of the League client
  foreach ($a in $apps) {
    Write-Host "==> $a"
    winget install -e --id $a --source winget --accept-source-agreements --accept-package-agreements
    if ($LASTEXITCODE -ne 0) {
      winget list -e --id $a --source winget | Out-Null
      if ($LASTEXITCODE -ne 0) { $failed += $a }
    }
  }
}

function Put($from, $to) {
  New-Item -ItemType Directory -Force -Path (Split-Path $to) | Out-Null
  if (Test-Path $to) { Copy-Item $to "$to.bak.$stamp" }
  Copy-Item $from $to -Force
  Write-Host "  $to"
}
Write-Host "==> Configs"
if ($Tiling) { Put "$repo\windows\glazewm\config.yaml" "$env:USERPROFILE\.glzr\glazewm\config.yaml" }
Put "$repo\windows\yasb\config.yaml"    "$env:USERPROFILE\.config\yasb\config.yaml"
Put "$repo\windows\yasb\styles.css"     "$env:USERPROFILE\.config\yasb\styles.css"
Put "$repo\wezterm\wezterm.lua"         "$env:USERPROFILE\.config\wezterm\wezterm.lua"
Put "$repo\wezterm\bg-blurred.png"      "$env:USERPROFILE\.config\wezterm\bg-blurred.png"
Put "$repo\starship\starship.toml"      "$env:USERPROFILE\.config\starship.toml"

Put "$repo\zellij\config.kdl"          "$env:APPDATA\Zellij\config\config.kdl"

# WezTerm normally opens WSL. Without a WSL distro, open PowerShell instead.
$distros = try { (& wsl.exe -l -q 2>$null) -join "" -replace "\0","" } catch { "" }
if ($LASTEXITCODE -ne 0 -or -not $distros.Trim()) { Set-Content -Encoding ascii "$env:USERPROFILE\.config\wezterm\local.lua" 'return { default_prog = { "powershell.exe", "-NoLogo" } }' }

Write-Host "==> Dark mode, accent, wallpaper"
$k = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize"
Set-ItemProperty $k AppsUseLightTheme 0 -Type DWord
Set-ItemProperty $k SystemUsesLightTheme 0 -Type DWord
$dwm = "HKCU:\Software\Microsoft\Windows\DWM"
Set-ItemProperty $dwm AccentColor ([BitConverter]::ToInt32([byte[]](0xa7,0xc0,0x80,0xff),0)) -Type DWord   # Everforest green #a7c080
Set-ItemProperty $dwm ColorPrevalence 1 -Type DWord
if ($Wallpaper) {
  $w = (Resolve-Path $Wallpaper).Path
  Add-Type -Namespace Dots -Name Wall -MemberDefinition '[DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern bool SystemParametersInfo(int a, int b, string c, int d);'
  if (-not [Dots.Wall]::SystemParametersInfo(20, 0, $w, 3)) { Write-Host "  wallpaper could not be set" }
}
if ($Tiling) {
$exe = Get-ChildItem "$env:ProgramFiles\glzr.io\GlazeWM" -Filter glazewm.exe -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
if ($exe) {
  $s = (New-Object -ComObject WScript.Shell).CreateShortcut("$([Environment]::GetFolderPath('Startup'))\GlazeWM.lnk")
  $s.TargetPath = $exe.FullName; $s.Arguments = "start"; $s.Save()
} else { Write-Host "  glazewm.exe not found, autostart not set" }
}
if ($failed) { Write-Host "Not installed: $($failed -join ', ')" -ForegroundColor Yellow }
Write-Host "Done. Sign out and in. Alt+Space launcher, Win+Z snap layouts, Win+Ctrl+Left/Right desktops. Turn on autostart in YASB and Flow Launcher."
