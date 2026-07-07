# Windows-side setup: install terminal tools + fonts, then copy configs into place.
# Run in PowerShell from the repo root:  ./windows/bootstrap.ps1
$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $PSScriptRoot   # dotfiles root (this script lives in windows/)

Write-Host "==> Installing WezTerm, Windows Terminal, Starship (winget)"
winget install -e --id wez.wezterm --accept-source-agreements --accept-package-agreements
winget install -e --id Microsoft.WindowsTerminal --accept-source-agreements --accept-package-agreements
winget install -e --id Starship.Starship --accept-source-agreements --accept-package-agreements

Write-Host "==> Installing JetBrainsMono Nerd Font (per-user)"
$tmp = Join-Path $env:TEMP "jbmono-nf"
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
Invoke-WebRequest "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip" -OutFile "$tmp\JB.zip"
Expand-Archive "$tmp\JB.zip" -DestinationPath $tmp -Force
$fontDir = "$env:LOCALAPPDATA\Microsoft\Windows\Fonts"
New-Item -ItemType Directory -Force -Path $fontDir | Out-Null
Get-ChildItem "$tmp\*.ttf" | ForEach-Object {
  $dst = Join-Path $fontDir $_.Name
  Copy-Item $_.FullName $dst -Force
  New-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts" `
    -Name "$($_.BaseName) (TrueType)" -Value $dst -PropertyType String -Force | Out-Null
}

Write-Host "==> Copying WezTerm + Starship configs to `$env:USERPROFILE\.config"
$cfg = "$env:USERPROFILE\.config"
New-Item -ItemType Directory -Force -Path "$cfg\wezterm" | Out-Null
Copy-Item "$repo\wezterm\wezterm.lua" "$cfg\wezterm\wezterm.lua" -Force
if (Test-Path "$repo\wezterm\bg-blurred.png") { Copy-Item "$repo\wezterm\bg-blurred.png" "$cfg\wezterm\bg-blurred.png" -Force }
Copy-Item "$repo\starship\starship.toml" "$cfg\starship.toml" -Force

Write-Host "Done. Make sure WSL is installed (wsl --install), then open WezTerm."
