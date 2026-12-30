param(
    [string]$Version = "0.2.0"
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
$Dist = Join-Path $Root "dist"
$Stage = Join-Path $Dist "SkyModHub-$Version-windows-x86_64"
$ZipOut = Join-Path $Dist "SkyModHub-$Version-windows-x86_64.zip"

$BloodBin = if (Get-Command blood -ErrorAction SilentlyContinue) {
    (Get-Command blood).Source
} else {
    Join-Path $env:LOCALAPPDATA "Programs\Blood\bin\blood.exe"
}

Write-Host "Building SkyModHub v$Version (windows-x86_64) in release mode..."
New-Item -ItemType Directory -Force -Path $Dist | Out-Null
Push-Location $Root
try {
    & $BloodBin build skymodhub.main --release -o (Join-Path $Dist "SkyModHub.exe")
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} finally {
    Pop-Location
}

if (Test-Path $Stage) { Remove-Item -Recurse -Force $Stage }
if (Test-Path $ZipOut) { Remove-Item -Force $ZipOut }
New-Item -ItemType Directory -Force -Path $Stage | Out-Null
Copy-Item (Join-Path $Dist "SkyModHub.exe") (Join-Path $Stage "SkyModHub.exe")
Copy-Item (Join-Path $Root "packaging\icon.png") (Join-Path $Stage "icon.png")

@"
SkyModHub v$Version (Windows x86-64)
===================================

Double-click SkyModHub.exe to launch.
It automatically discovers Modrinth, Prism, MultiMC, ATLauncher,
Lunar Client, and Vanilla .minecraft instances under %APPDATA% and %USERPROFILE%.

Every config edit creates a one-time .skymodhub.bak backup before modifying a file.
"@ | Set-Content -Encoding UTF8 (Join-Path $Stage "README.txt")

Compress-Archive -Path $Stage -DestinationPath $ZipOut -Force
Remove-Item -Recurse -Force $Stage

Write-Host "Done: $ZipOut"
