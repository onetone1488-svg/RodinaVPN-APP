# RodinaVPN — Flutter setup script
# Extracts Flutter SDK and adds to PATH permanently

$ZipPath    = "C:\Users\oneto\Downloads\flutter_sdk.zip"
$ExtractTo  = "C:\Users\oneto"
$FlutterBin = "C:\Users\oneto\flutter\bin"

# --- Step 1: Extract if needed ---
if (-not (Test-Path $FlutterBin)) {
    if (-not (Test-Path $ZipPath)) {
        Write-Host "ERROR: Flutter ZIP not found at $ZipPath" -ForegroundColor Red
        Write-Host "Download it from: https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.41.9-stable.zip"
        exit 1
    }
    Write-Host "Extracting Flutter SDK (may take 1-2 min)..." -ForegroundColor Yellow
    Expand-Archive -Path $ZipPath -DestinationPath $ExtractTo -Force
    Write-Host "✓ Extracted to $ExtractTo\flutter" -ForegroundColor Green
} else {
    Write-Host "✓ Flutter already extracted at $FlutterBin" -ForegroundColor Green
}

# --- Step 2: Add to PATH ---
$currentPath = [Environment]::GetEnvironmentVariable("PATH", "User")
if ($currentPath -notlike "*$FlutterBin*") {
    [Environment]::SetEnvironmentVariable("PATH", "$FlutterBin;$currentPath", "User")
    Write-Host "✓ Flutter added to user PATH" -ForegroundColor Green
} else {
    Write-Host "✓ Flutter already in PATH" -ForegroundColor Green
}
$env:PATH = "$FlutterBin;$env:PATH"

# --- Step 3: Accept Android licenses ---
Write-Host "`nRunning flutter doctor..." -ForegroundColor Yellow
flutter doctor

Write-Host "`n✅ Flutter setup complete!" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Restart PowerShell (so PATH is reloaded)"
Write-Host "  2. cd C:\Users\oneto\RodinaVPN"
Write-Host "  3. .\scripts\build.ps1 android   <- builds APK"
Write-Host "  4. .\scripts\build.ps1 windows   <- builds Windows EXE"
