# Aku — fork of xiaozhi-esp32

Custom firmware for the Spotpear ESP32-S3 1.28" BOX, branded as **Aku** —
a friendly Russian-speaking AI buddy for kids.

Forked from [78/xiaozhi-esp32](https://github.com/78/xiaozhi-esp32) at tag `v2.1.0`.

## What's different from upstream

| Change | File | Purpose |
|---|---|---|
| Hardcoded OTA URL | `sdkconfig.aku.defaults` | Always use `http://192.168.137.1:8000/xiaozhi/v1/`, ignore NVS override (no first-run activation through xiaozhi.me) |
| `ota.cc::GetCheckVersionUrl()` | `main/ota.cc` | Always returns `CONFIG_OTA_URL`, never reads NVS — survives network changes without setup mode |
| BOOT-click never enters setup mode | `main/boards/sp-esp32-s3-1.28-box/sp-esp32-s3-1.28-box.cc` | Short BOOT click = chat (always). Setup mode only via long-press (5+ s). Prevents kids from accidentally wiping Wi-Fi credentials |
| Default emoji collection = `aku` | `main/CMakeLists.txt` | Use Aku peach pixel-faces (6 states) instead of default twemoji |
| Russian UI | `sdkconfig.aku.defaults` | `CONFIG_LANGUAGE_RU_RU=y` |
| Wake-word "Jarvis" | `sdkconfig.aku.defaults` | `CONFIG_SR_WN_WN9_JARVIS_TTS=y` |
| GCC 14 format warnings demoted | `CMakeLists.txt` | `idf_build_set_property(COMPILE_OPTIONS "-Wno-error=format" APPEND)` — needed for `espressif2022/esp_emote_gfx` 2.0.0 to compile under IDF 5.4 |
| `aku/` folder | new | Build helpers, patches, AKU PNG sources |

## Hardware

- **Board:** Spotpear ESP32-S3 1.28" BOX (`sp-esp32-s3-1.28-box`)
  - GC9A01 round 240×240 IPS LCD
  - ES8311 audio codec + ES7210 dual mic
  - CST816D capacitive touch
  - 16 MB flash, 8 MB PSRAM
- **Build target:** ESP32-S3, IDF v5.4.x

## Build

Prerequisites: ESP-IDF v5.4.x activated (`export.ps1`).

```powershell
# 1. Fetch managed_components (idf_component_manager)
idf.py set-target esp32s3

# 2. Apply Aku patches to managed_components (idempotent)
.\aku\apply-patches.ps1

# 3. Build
$env:SDKCONFIG_DEFAULTS = "sdkconfig.defaults;sdkconfig.defaults.esp32s3;sdkconfig.aku.defaults"
idf.py build

# 4. Flash via USB-C data cable
idf.py -p COM8 flash monitor
```

Or use the wrapper:

```powershell
.\build-aku.ps1
```

## Companion server stack

The firmware talks to a custom server stack (not in this repo):

```
┌────────────────────────────┐    OTA POST                       ┌──────────────────────────┐
│ Aku ESP32-S3 (this repo)   │ ────────────►                     │ aku-router.py            │
│ /xiaozhi/v1/               │                                   │ port 8000  (HTTP+WS)     │
│                            │   WS upgrade  ►  ws-proxy  ►      └─────────┬────────────────┘
└────────────────────────────┘                                              │
                                                                            ▼ loopback
                                                       ┌──────────────────────────┐
                                                       │ xinnan-tech/xiaozhi-     │
                                                       │ esp32-server :8001       │
                                                       │  • OpenAI Whisper STT    │
                                                       │  • OpenAI GPT-4o-mini    │
                                                       │  • Edge-TTS Russian      │
                                                       └──────────────────────────┘
```

The Aku companion router (`aku-router.py`) sits in front of xinnan-tech and:
1. Serves the OTA HTTP endpoint that xiaozhi-esp32 pings at boot
2. Reverse-proxies the WebSocket to xinnan-tech on `127.0.0.1:8001`
   (loopback bypasses Windows Hotspot firewall quirks)

The router source isn't included here — it's part of the Aku project repo.

## Wake-word

`Jarvis` (English, `wn9_jarvis_tts` model from ESP-SR). After short startup,
the device listens passively. Saying **"Jarvis"** opens chat without pressing BOOT.

To change wake-word:
1. Pick another model from `managed_components/espressif__esp-sr/model/wakenet_model/`
2. Edit `CONFIG_SR_WN_WN9_*=y` in `sdkconfig.aku.defaults`
3. Rebuild

## License

Same as upstream xiaozhi-esp32 (see `LICENSE` at the repo root).
Aku changes © 2026 BeksOk; same license.
