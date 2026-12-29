# Build Windows installer on the PC from a git clone (NOT the Syncthing folder).
# Usage (in the PC clone):  .\scripts\win-build.ps1 -Releases D:\work\coding\releases
param(
  [string]$Releases = $env:CODING_RELEASES   # synced folder that receives installers
)
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)

git pull --ff-only
Remove-Item -Recurse -Force node_modules -ErrorAction SilentlyContinue
npm ci
npm run tauri build

$files = Get-ChildItem 'src-tauri\target\release\bundle\nsis\*.exe'
$files | ForEach-Object { Write-Host "Built: $($_.FullName)" }
if ($Releases) {
  $dest = Join-Path $Releases 'tasknotes-timer'
  New-Item -ItemType Directory -Force $dest | Out-Null
  $files | Copy-Item -Destination $dest -Force
  Write-Host "Copied to $dest"
} else {
  Write-Warning 'No -Releases / $env:CODING_RELEASES set; installer left in bundle dir.'
}
