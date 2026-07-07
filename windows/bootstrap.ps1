# Windows-side setup: install terminal tools + fonts, copy configs, set up the hotkey.
# Run in PowerShell from the repo root:  ./windows/bootstrap.ps1
$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $PSScriptRoot   # dotfiles root (this script lives in windows/)

Write-Host "==> Installing WezTerm, Windows Terminal, Starship, AutoHotkey (winget)"
winget install -e --id wez.wezterm --accept-source-agreements --accept-package-agreements
winget install -e --id Microsoft.WindowsTerminal --accept-source-agreements --accept-package-agreements
winget install -e --id Starship.Starship --accept-source-agreements --accept-package-agreements
winget install -e --id AutoHotkey.AutoHotkey --accept-source-agreements --accept-package-agreements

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

Write-Host "==> WezTerm quake-toggle hotkey (AutoHotkey, Ctrl+Shift+T)"
$ahkDir = "$cfg\ahk"
New-Item -ItemType Directory -Force -Path $ahkDir | Out-Null
Copy-Item "$repo\windows\wezterm-toggle.ahk" "$ahkDir\wezterm-toggle.ahk" -Force
$ahkExe = Get-ChildItem "$env:LOCALAPPDATA\Programs\AutoHotkey" -Recurse -Filter "AutoHotkey64.exe" -ErrorAction SilentlyContinue |
  Select-Object -First 1 -ExpandProperty FullName
if ($ahkExe) {
  $ws = New-Object -ComObject WScript.Shell
  $startup = [Environment]::GetFolderPath('Startup')
  $sc = $ws.CreateShortcut("$startup\WezTerm-Toggle.lnk")
  $sc.TargetPath = $ahkExe
  $sc.Arguments  = "`"$ahkDir\wezterm-toggle.ahk`""
  $sc.Description = "WezTerm quake toggle (Ctrl+Shift+T)"
  $sc.Save()
  Start-Process $ahkExe -ArgumentList "`"$ahkDir\wezterm-toggle.ahk`""
  Write-Host "   Ctrl+Shift+T toggle installed and running."
} else {
  Write-Host "   AutoHotkey exe not found yet; open a new shell and re-run to finish the hotkey."
}

Write-Host "Done. Make sure WSL is installed (wsl --install), then press Ctrl+Shift+T."
