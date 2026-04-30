# Aku post-fetch patches for managed_components.
# managed_components/ is gitignored upstream, so xiaozhi-esp32 pulls it via
# idf_component_manager. After 'idf.py reconfigure' downloads the components,
# run this script to apply our fixes:
#   1. Add missing #include <string.h> in esp_emote_gfx/gfx_render.c
#   2. Convert %d/%lu → %u with explicit casts in esp_emote_gfx/gfx_refr.c
#   3. Copy our 6 AKU pixel-face PNG into 78__xiaozhi-fonts/png/aku/
#
# Idempotent — safe to run multiple times.

$ErrorActionPreference = "Stop"
$repo = Split-Path $PSScriptRoot -Parent
$mc   = Join-Path $repo "managed_components"

if (-not (Test-Path $mc)) {
    Write-Error "managed_components/ not found. Run 'idf.py reconfigure' first."
    exit 1
}

# 1. esp_emote_gfx patches
$gfx = Join-Path $mc "espressif2022__esp_emote_gfx"
if (Test-Path $gfx) {
    $renderC = Join-Path $gfx "src/core/gfx_render.c"
    if (Test-Path $renderC) {
        $body = Get-Content $renderC -Raw
        if ($body -notmatch '#include <string.h>') {
            Write-Host "Patching gfx_render.c (add #include <string.h>)..."
            $body = $body -replace '(?m)^(#include "esp_log.h")', "#include <string.h>`r`n`r`n`$1"
            Set-Content $renderC -Value $body -NoNewline
        } else {
            Write-Host "gfx_render.c already has <string.h>"
        }
    }

    $refrC = Join-Path $gfx "src/core/gfx_refr.c"
    if (Test-Path $refrC) {
        $body = Get-Content $refrC -Raw
        if ($body -match 'Merged area \[%d\] into \[%d\], saved %lu') {
            Write-Host "Patching gfx_refr.c (format specifiers)..."
            $body = $body.Replace(
                'ESP_LOGD(TAG, "Merged area [%d] into [%d], saved %lu pixels",' + "`r`n" +
                '                         src_idx, dst_idx, separate_size - merged_size);',
                'ESP_LOGD(TAG, "Merged area [%u] into [%u], saved %u pixels",' + "`r`n" +
                '                         (unsigned)src_idx, (unsigned)dst_idx,' + "`r`n" +
                '                         (unsigned)(separate_size - merged_size));'
            )
            Set-Content $refrC -Value $body -NoNewline
        } else {
            Write-Host "gfx_refr.c already patched (or upstream already fixed)"
        }
    }
}

# 2. Copy AKU emoji PNGs into 78__xiaozhi-fonts so build_default_assets.py finds them.
$fonts = Join-Path $mc "78__xiaozhi-fonts"
if (Test-Path $fonts) {
    $dst = Join-Path $fonts "png/aku"
    if (-not (Test-Path $dst)) { New-Item -ItemType Directory -Path $dst | Out-Null }
    $src = Join-Path $PSScriptRoot "emoji-aku"
    Get-ChildItem (Join-Path $src "*.png") | ForEach-Object {
        Copy-Item $_.FullName -Destination $dst -Force
    }
    Write-Host "AKU emojis copied → $dst"
} else {
    Write-Warning "78__xiaozhi-fonts not found. Run 'idf.py reconfigure' first."
}

Write-Host "OK — patches applied."
