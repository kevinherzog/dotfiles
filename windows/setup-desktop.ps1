# Hyprland-like Windows 11: GlazeWM (tiling) + YASB (bar) + Flow Launcher, Everforest colours.
# Run in a normal (not admin) PowerShell from the repo root:
#   powershell -ExecutionPolicy Bypass -File .\windows\setup-desktop.ps1 [-Tft] [-NoInstall]
# Existing configs are backed up. No AutoHotkey on purpose: it can upset Riot Vanguard.
param([switch]$Tft, [switch]$NoInstall)
$ErrorActionPreference = "Stop"
$repo  = Split-Path -Parent $PSScriptRoot
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$failed = @()

if (-not $NoInstall) {
  $apps = "Git.Git","glzr-io.glazewm","AmN.yasb","Flow-Launcher.Flow-Launcher","wez.wezterm","Starship.Starship","Zellij.Zellij","Discord.Discord","DEVCOM.JetBrainsMonoNerdFont"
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
Put "$repo\windows\glazewm\config.yaml" "$env:USERPROFILE\.glzr\glazewm\config.yaml"
Put "$repo\windows\yasb\config.yaml"    "$env:USERPROFILE\.config\yasb\config.yaml"
Put "$repo\windows\yasb\styles.css"     "$env:USERPROFILE\.config\yasb\styles.css"
Put "$repo\wezterm\wezterm.lua"         "$env:USERPROFILE\.config\wezterm\wezterm.lua"
Put "$repo\wezterm\bg-blurred.png"      "$env:USERPROFILE\.config\wezterm\bg-blurred.png"
Put "$repo\starship\starship.toml"      "$env:USERPROFILE\.config\starship.toml"

Put "$repo\zellij\config.kdl"          "$env:APPDATA\Zellij\config\config.kdl"

Write-Host "==> Dark mode, start with Windows"
$k = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize"
Set-ItemProperty $k AppsUseLightTheme 0 -Type DWord
Set-ItemProperty $k SystemUsesLightTheme 0 -Type DWord
$exe = Get-ChildItem "$env:ProgramFiles\glzr.io\GlazeWM" -Filter glazewm.exe -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
if ($exe) {
  $s = (New-Object -ComObject WScript.Shell).CreateShortcut("$([Environment]::GetFolderPath('Startup'))\GlazeWM.lnk")
  $s.TargetPath = $exe.FullName; $s.Arguments = "start"; $s.Save()
} else { Write-Host "  glazewm.exe not found, autostart not set" }
if ($failed) { Write-Host "Not installed: $($failed -join ', ')" -ForegroundColor Yellow }
Write-Host "Done. Sign out and in. Alt+Enter terminal, Alt+Space launcher, Alt+1..0 workspaces, Alt+Shift+E quits GlazeWM."
