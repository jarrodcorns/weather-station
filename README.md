# Weather Station — Sedgefield Wind

A wind and rain station dashboard for **paraglider pilots** at the **Cloud 9 launch site, Sedgefield**
(Western Cape, South Africa). It reads an **Argent Data Systems WR-01** wind/rain sensor interface and
serves a mobile-friendly dashboard over Wi-Fi. It works with no internet on site: phones join the
station's own hotspot and open the dashboard.

![Dashboard](docs/screenshot-dashboard.png)

*Screenshot from a simulated WR-01 feed (no real station data).*

## Easiest install (3 steps)

1. **Plug the NodeMCU (ESP8266) into your PC** with a USB data cable.
2. **Run one line.** Windows (PowerShell):

   ```powershell
   irm https://raw.githubusercontent.com/jarrodcorns/weather-station/main/install/flash.ps1 | iex
   ```

   Linux / macOS (Terminal):

   ```bash
   curl -fsSL https://raw.githubusercontent.com/jarrodcorns/weather-station/main/install/flash.sh | bash
   ```

   It downloads the latest release, checks the SHA-256 sums, gets esptool (the standalone build, no Python needed),
   finds the USB port, erases the board, flashes and verifies. Or double-click
   [install/flash-windows.bat](install/flash-windows.bat).
3. **Join the hotspot `Sedgefield-Wind`** (password **`changeme123`**) and open **http://192.168.4.1**.
   Sign in as admin with **`changeme123`** and change both passwords in Settings straight away.

**Update a running station** (keeps settings and history), with a chosen port:

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/jarrodcorns/weather-station/main/install/flash.ps1))) -Port COM7 -Update
```

Add `-Gsm` for the 4G-modem build, `-DryRun` to test without writing. Linux/macOS: `... | bash -s -- --update`.

## Other boards — one repository each

| Board | Repository | One-line install |
|---|---|---|
| **ESP8266** (NodeMCU) | this repository | see above |
| **ESP32-C3** | [jarrodcorns/weather-station-esp32c3](https://github.com/jarrodcorns/weather-station-esp32c3) | `irm https://raw.githubusercontent.com/jarrodcorns/weather-station-esp32c3/main/install/flash.ps1 \| iex` |
| **ESP32-C6** | [jarrodcorns/weather-station-esp32c6](https://github.com/jarrodcorns/weather-station-esp32c6) | `irm https://raw.githubusercontent.com/jarrodcorns/weather-station-esp32c6/main/install/flash.ps1 \| iex` |
| **Raspberry Pi** | [jarrodcorns/weather-station-rpi](https://github.com/jarrodcorns/weather-station-rpi) | `curl -fsSL https://raw.githubusercontent.com/jarrodcorns/weather-station-rpi/main/rpi/get.sh \| sudo bash` |

The full install guide for all boards (PDF) is attached to the
[ESP32-C3](https://github.com/jarrodcorns/weather-station-esp32c3/releases/latest),
[ESP32-C6](https://github.com/jarrodcorns/weather-station-esp32c6/releases/latest) and
[Raspberry Pi](https://github.com/jarrodcorns/weather-station-rpi/releases/latest) releases.
The ESP repositories share one source tree: `src/platform.h` is the thin ESP8266 / ESP32 layer and `src/pins.h`
holds the pins per board, so this repository also builds `pio run -e esp32c3` and `pio run -e esp32c6`.

## Features

* Live wind direction dial (true north, flyable direction window), 20-minute average / gust / lull.
* Flyability verdict against configurable limits (wind range, gust, gust spread, direction window). Advisory only.
* Rainfall: rate, last hour, today, 24 h, 7 and 30 days, tips today.
* Live wind chart (last 10 minutes), history charts (1 h to 1 year) with direction and rainfall, CSV export (admin).
* Forecast vs measured, hourly forecast cards (Open-Meteo), site map with wind arrow.
* Offline viewer for downloaded history files (`offline-viewer/`).
* Admin sign-in protects settings, CSV export, Site page, WR-01 console and firmware update
  (5 wrong passwords lock sign-in for 30 minutes).
* ESP8266: own hotspot with captive portal, phone-hotspot / home Wi-Fi client, optional 4G modem build,
  OTA firmware update, push notifications (ntfy / Telegram), history on flash (14 days minute + 2 years hourly).

## Install

| Platform | Guide | Files |
|---|---|---|
| **ESP8266** (NodeMCU, firmware v1.2.11) | [install/esp8266/README.md](install/esp8266/README.md) | [install/esp8266/](install/esp8266/), also on the [Releases](https://github.com/jarrodcorns/weather-station/releases) page |
| **Raspberry Pi** (Python 3 service) | [rpi/README.md](rpi/README.md) | [rpi/](rpi/), one-command install: `curl -fsSL https://raw.githubusercontent.com/jarrodcorns/weather-station/main/rpi/get.sh \| sudo bash` |

### Default passwords — change them

| Item | Public default |
|---|---|
| Station hotspot | `Sedgefield-Wind` / `changeme123` (ESP8266 only) |
| Admin password | `changeme123` |

**Change the admin password (and the hotspot password) right after the first boot.**

## Repository layout

```
src/               firmware for ESP8266 / ESP32-C3 / ESP32-C6 (Arduino / PlatformIO; platform.h, pins.h)
web/               dashboard (index.htm, app.js, app.css) and offline viewer page, shared by ESP and Pi
offline-viewer/    standalone viewer for exported history CSV/JSON
data/              LittleFS content generated by the build (gzipped web files, firmware copy for OTA download)
install/           one-line installers flash.ps1 / flash.sh / flash-windows.bat
install/esp8266/   ESP8266 binaries, flashing helpers, ESP Web Tools manifests, install guide
release/           ESP8266 binaries (same as install/esp8266)
rpi/               Raspberry Pi service, systemd unit, install.sh, one-command installer get.sh
docs/              detailed feature and version notes
test/host/         host unit tests (g++, node)
tools/             build helpers and a preview server with simulated data
```

## Build the ESP8266 firmware

```
pip install platformio
cp src/default_sta.example.h src/default_sta.h   # optional pre-set Wi-Fi network (git-ignored)
pio run -e nodemcu          # Wi-Fi build
pio run -e nodemcu_gsm      # Wi-Fi + GSM build
pio run -e esp32c3          # same source for the ESP32-C3 (see weather-station-esp32c3)
pio run -e esp32c6          # and the ESP32-C6
```

## Tests

```
g++ -std=c++17 -I src -I <ArduinoJson>/src -o /tmp/test_parse test/host/test_parse.cpp && /tmp/test_parse
g++ -std=c++17 -I src -o /tmp/test_rain test/host/test_rain.cpp && /tmp/test_rain
node test/host/test_web_caps.js
python3 tools/preview_server.py 8080     # dashboard with simulated data at http://localhost:8080
```

## License

[MIT](LICENSE)
