# Continue the build without nuking build/ — ninja will pick up from where it stopped.
$ErrorActionPreference = "Stop"
$env:IDF_TOOLS_PATH = "D:\esp\.espressif"
$env:SDKCONFIG_DEFAULTS = "sdkconfig.defaults;sdkconfig.defaults.esp32s3;sdkconfig.aku.defaults"

& "D:\esp\esp-idf\export.ps1"
Set-Location "D:\aku-firmware\xiaozhi-esp32"
idf.py build
if ($LASTEXITCODE -ne 0) { throw "build failed" }
Write-Host "DONE"
