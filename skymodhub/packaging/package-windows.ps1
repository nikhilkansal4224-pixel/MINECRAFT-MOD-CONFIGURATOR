param(
    [string]$Version = "0.2.1"
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
$Dist = Join-Path $Root "dist"
$ExePath = Join-Path $Dist "SkyModHub.exe"
$IssPath = Join-Path $PSScriptRoot "skymodhub.iss"

$BloodBin = if (Get-Command blood -ErrorAction SilentlyContinue) {
    (Get-Command blood).Source
} else {
    Join-Path $env:LOCALAPPDATA "Programs\Blood\bin\blood.exe"
}

function Sign-IfConfigured([string]$FilePath) {
    if (-not $env:WINDOWS_CERT_PFX -or -not $env:WINDOWS_CERT_PASSWORD) { return }
    $Signtool = (Get-Command signtool -ErrorAction SilentlyContinue).Source
    if (-not $Signtool) {
        $Found = Get-ChildItem "C:\Program Files (x86)\Windows Kits\10\bin" -Recurse -Filter "signtool.exe" -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -match '\\x64\\' } |
            Sort-Object FullName -Descending |
            Select-Object -First 1
        if ($Found) { $Signtool = $Found.FullName }
    }
    if (-not $Signtool) {
        Write-Warning "signtool.exe not found; skipping signing for $FilePath"
        return
    }
    Write-Host "Signing $FilePath..."
    & $Signtool sign /fd SHA256 /f $env:WINDOWS_CERT_PFX /p $env:WINDOWS_CERT_PASSWORD /tr http://timestamp.digicert.com /td SHA256 $FilePath
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

Write-Host "Building SkyModHub v$Version (windows-x86_64) in release mode..."
New-Item -ItemType Directory -Force -Path $Dist | Out-Null
Push-Location $Root
try {
    & $BloodBin build skymodhub.main --release -o $ExePath
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} finally {
    Pop-Location
}

Sign-IfConfigured $ExePath

$Iscc = (Get-Command iscc -ErrorAction SilentlyContinue).Source
if (-not $Iscc) {
    $Candidate = "C:\Program Files (x86)\Inno Setup 6\ISCC.exe"
    if (Test-Path $Candidate) { $Iscc = $Candidate }
}
if (-not $Iscc) {
    throw "Inno Setup 6 (ISCC.exe) not found. Install via: choco install innosetup -y  or  winget install JRSoftware.InnoSetup"
}

Write-Host "Building Windows installer via Inno Setup..."
& $Iscc "/DMyAppVersion=$Version" $IssPath
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Remove-Item -Force $ExePath -ErrorAction SilentlyContinue
$SetupOut = Join-Path $Dist "SkyModHub-$Version-windows-x86_64-Setup.exe"
Sign-IfConfigured $SetupOut
Write-Host "Done: $SetupOut"
