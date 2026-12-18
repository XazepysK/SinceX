param([switch]$Yes)
# SinceX installer (Windows)
# irm https://raw.githubusercontent.com/XazepysK/SinceX/main/install.ps1 | iex

$ErrorActionPreference = 'Stop'
$Owner = 'XazepysK'
$Repo = 'SinceX'
$Tag = 'bin'
$Os = 'windows'
$Arch = if ([Environment]::Is64BitOperatingSystem) { 'x86_64' } else { 'x86' }
$Asset = "sincex-$Os-$Arch.exe"
$Url = "https://github.com/$Owner/$Repo/releases/download/$Tag/$Asset"
$DestDir = Join-Path $env:USERPROFILE '.sincex\bin'
$Dest = Join-Path $DestDir 'sx.exe'

$yes = $Yes -or ($env:SINCEX_YES -eq '1')
if (-not $yes) {
  $a = Read-Host "Install SinceX ($Os/$Arch) to $DestDir and add user PATH? [y/N]"
  if ($a -notin @('y','Y','yes','YES')) { Write-Host 'Cancelled.'; return }
}

Write-Host "Detected: $Os/$Arch"
Write-Host "Downloading: $Url"
New-Item -ItemType Directory -Force -Path $DestDir | Out-Null
Invoke-WebRequest -Uri $Url -OutFile $Dest -UseBasicParsing

$p = [Environment]::GetEnvironmentVariable('Path','User')
if (-not $p) { $p = '' }
if ($p -notlike "*$DestDir*") {
  [Environment]::SetEnvironmentVariable('Path', ($p + ';' + $DestDir), 'User')
  Write-Host 'PATH updated (user).'
}
Write-Host "Installed: $Dest"
$dep = if ($yes) { 'y' } else { Read-Host 'Install/check dependencies now (runs: sx setup)? [y/N]' }
if ($dep -in @('y','Y','yes','YES')) { & $Dest setup } else { Write-Host 'Skipped dependency setup. Run: sx setup' }
Write-Host 'Done. Reopen terminal, then run: sx --help'