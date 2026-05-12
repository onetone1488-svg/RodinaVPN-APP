# RodinaVPN — Build script
# Usage:
#   .\scripts\build.ps1 android    — builds APK
#   .\scripts\build.ps1 windows    — builds Windows EXE
#   .\scripts\build.ps1 all        — builds both

param(
    [string]$Target = "all"
)

$ErrorActionPreference = "Stop"
$Root = Split-Path $PSScriptRoot -Parent
Set-Location $Root

function Check-Flutter {
    try { flutter --version | Out-Null; return $true }
    catch { return $false }
}

if (-not (Check-Flutter)) {
    Write-Host "Flutter not found. Running setup..." -ForegroundColor Yellow
    & "$PSScriptRoot\setup_flutter.ps1"
    $env:PATH = "C:\Users\oneto\flutter\bin;$env:PATH"
}

Write-Host "=== RodinaVPN Build ===" -ForegroundColor Cyan
Write-Host "Flutter: $(flutter --version 2>&1 | Select-Object -First 1)"

# Get dependencies
Write-Host "`n[1/3] Getting dependencies..." -ForegroundColor Yellow
flutter pub get

# Generate code
Write-Host "`n[2/3] Generating code..." -ForegroundColor Yellow
dart run build_runner build --delete-conflicting-outputs

# Build
Write-Host "`n[3/3] Building..." -ForegroundColor Yellow

if ($Target -eq "android" -or $Target -eq "all") {
    Write-Host "`nBuilding Android APK (arm64)..." -ForegroundColor Cyan
    flutter build apk --release --target-platform android-arm64
    $apk = "build\app\outputs\flutter-apk\app-arm64-v8a-release.apk"
    if (Test-Path $apk) {
        $size = [math]::Round((Get-Item $apk).Length / 1MB, 1)
        Write-Host "✅ Android APK: $apk ($size MB)" -ForegroundColor Green
    }
}

if ($Target -eq "windows" -or $Target -eq "all") {
    Write-Host "`nBuilding Windows..." -ForegroundColor Cyan
    flutter build windows --release
    $exe = "build\windows\x64\runner\Release\hiddify.exe"
    if (Test-Path $exe) {
        $size = [math]::Round((Get-Item $exe).Length / 1MB, 1)
        Write-Host "✅ Windows EXE: $exe ($size MB)" -ForegroundColor Green
        Write-Host "   Full folder: build\windows\x64\runner\Release\" -ForegroundColor Gray
    }
}

Write-Host "`n🎉 Build complete!" -ForegroundColor Green
