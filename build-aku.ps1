# Build the Aku firmware (Spotpear 1.28-BOX with hardcoded OTA URL)
$ErrorActionPreference = "Stop"

$env:IDF_TOOLS_PATH = "D:\esp\.espressif"
$env:SDKCONFIG_DEFAULTS = "sdkconfig.defaults;sdkconfig.defaults.esp32s3;sdkconfig.aku.defaults"

Write-Host "=== Activating ESP-IDF env ===" -ForegroundColor Cyan
& "D:\esp\esp-idf\export.ps1"

Write-Host "=== Working dir ===" -ForegroundColor Cyan
Set-Location "D:\aku-firmware\xiaozhi-esp32"

# Wipe any previous sdkconfig so our defaults are applied cleanly.
if (Test-Path .\sdkconfig) {
    Write-Host "Removing existing sdkconfig"
    Remove-Item .\sdkconfig -Force
}
if (Test-Path .\build) {
    Write-Host "Removing existing build/ to force a clean build"
    Remove-Item .\build -Recurse -Force
}

Write-Host "=== set-target esp32s3 ===" -ForegroundColor Cyan
idf.py set-target esp32s3
if ($LASTEXITCODE -ne 0) { throw "set-target failed" }

Write-Host "=== build ===" -ForegroundColor Cyan
idf.py build
if ($LASTEXITCODE -ne 0) { throw "build failed" }

Write-Host "=== DONE ===" -ForegroundColor Green
Write-Host "Binary: D:\aku-firmware\xiaozhi-esp32\build\xiaozhi.bin"
