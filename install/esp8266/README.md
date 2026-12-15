# ESP8266 install (NodeMCU v2/v3, 4 MB flash) — firmware v1.2.11

Two firmware builds:

| File | What it is |
|---|---|
| `firmware-wifi.bin` | Wi-Fi only. Use this unless you have the optional 4G modem. |
| `firmware-gsm.bin` | Same, plus the optional SIMCom A7670E / SIM7600 4G modem driver. |
| `full-flash-fresh-install-wifi-4MB.bin` | **Fresh installs only.** Whole 4 MB flash: firmware at `0x0` + an empty, initial LittleFS at `0x200000`. |
| `full-flash-fresh-install-gsm-4MB.bin` | Same, GSM build. |
| `flash-windows.bat`, `flash-windows.ps1` | Windows helpers for the commands below. |
| `manifest-wifi.json`, `manifest-gsm.json` | ESP Web Tools manifests for browser flashing. |
| `SHA256SUMS.txt` | Checksums of the binaries. |

> **Updating a station that is already running?** Flash **only** `firmware-wifi.bin` / `firmware-gsm.bin` at `0x0`
> (or use *Maintenance → Firmware update* in the dashboard). That keeps the settings (EEPROM) and the stored
> history (LittleFS). The full-flash images and `erase_flash` wipe history and settings.

The binaries in this public repository were rebuilt from placeholder defaults:
hotspot password `changeme123`, admin password `changeme123`, no pre-set Wi-Fi network.

## 1. Wiring the WR-01

Use the WR-01 **TTL** port (Port 2), 3.3 V logic, default 115200 8N1.

| WR-01 terminal | NodeMCU pin | Note |
|---|---|---|
| **TX** (TTL out, 3.3 V) | **D5** (GPIO14) | WR-01 → ESP |
| **RX** (TTL in, 3.3 V, **not 5 V tolerant, max 3.5 V**) | **D6** (GPIO12) | ESP → WR-01. The ESP8266 pins are 3.3 V, so this is fine. |
| **ALM** (open-drain alarm, optional) | **D7** (GPIO13) | Uses the ESP internal pull-up. |
| **GND** | **GND** | Common ground is required. |
| **V+** (3.8–24 V DC) | see power notes | Power input of the WR-01. |
| TXI | *do not connect* | Inverted output that swings from 0 V to V+. |

Do not use the boot-strap pins D3, D4 or D8, and leave RX/TX (USB serial) free.

### Power notes

* Power the NodeMCU from its USB connector (5 V). The NodeMCU **Vin** pin is the 5 V USB rail.
* The WR-01 accepts 3.8–24 V on V+ and draws about 8 mA. The simplest option is to power it from the
  NodeMCU's **Vin (5 V)** pin and share GND.
* **If the WR-01 is powered from a higher-voltage supply (for example 12 V or 19 V), that supply must go
  only to the WR-01 V+ terminal. Never connect it to the ESP Vin pin or to any ESP GPIO.** Only GND is shared
  between the two boards. A 19 V supply on Vin will destroy the NodeMCU.
* Never connect the WR-01 **TXI** output to the ESP: its level follows V+ and can be far above 3.3 V.

## 2. Flash over USB with esptool

Install esptool once: `pip install esptool` (Python 3). Find the serial port: Windows `COMx` in Device
Manager, Linux `/dev/ttyUSB0`, macOS `/dev/cu.usbserial-*`. Replace `COM5` below.

**Fresh install** (new board, or a board you want to reset completely):

```
python -m esptool --chip esp8266 --port COM5 --baud 460800 erase_flash
python -m esptool --chip esp8266 --port COM5 --baud 460800 write_flash 0x0 full-flash-fresh-install-wifi-4MB.bin
```

Or, without the combined image, write the firmware and an empty filesystem separately
(`littlefs.bin` from `pio run -t buildfs`):

```
python -m esptool --chip esp8266 --port COM5 --baud 460800 write_flash 0x0 firmware-wifi.bin 0x200000 littlefs.bin
```

**Update** an existing station (keeps settings and history):

```
python -m esptool --chip esp8266 --port COM5 --baud 460800 write_flash 0x0 firmware-wifi.bin
```

Use `...-gsm...` files for the GSM build. On Linux/macOS use `python3 -m esptool`.

Flash layout (4 MB, `eagle.flash.4m2m`): `0x000000` firmware (max 1 MB), `0x100000` OTA slot,
`0x200000–0x3F9FFF` LittleFS (history), `0x3FB000` EEPROM (settings).

### Windows helper

```
flash-windows.bat COM5 fresh wifi
flash-windows.bat COM5 update wifi
.\flash-windows.ps1 -Port COM5 -Mode update -Build gsm
```

### Browser flashing (ESP Web Tools)

1. Open <https://esphome.github.io/esp-web-tools/> in Chrome or Edge on a desktop computer (needs Web Serial).
2. Serve this folder locally, e.g. `python -m http.server 8000` inside `install/esp8266/`, or host it on
   GitHub Pages.
3. Use the manifest `http://localhost:8000/manifest-wifi.json` (or `manifest-gsm.json`) with the page's
   install option, connect the board and choose the port.

The manifests install the **full-flash fresh-install** image, so browser flashing is meant for new boards.
For updates of a running station, use the dashboard's *Firmware update* instead.

You can also use the [ESP Web Tool flasher](https://espressif.github.io/esptool-js/) and add
`full-flash-fresh-install-wifi-4MB.bin` at offset `0x0`.

### PlatformIO (build from source)

```
git clone https://github.com/jarrodcorns/weather-station.git
cd weather-station
pip install platformio
cp src/default_sta.example.h src/default_sta.h     # optional: put a pre-set Wi-Fi network in it
pio run -e nodemcu            # Wi-Fi build   (or: pio run -e nodemcu_gsm)
pio run -e nodemcu -t upload --upload-port COM5          # firmware only
pio run -e nodemcu -t buildfs                            # builds littlefs.bin (fresh boards only)
```

`pio run -t uploadfs` writes LittleFS and **erases history**, so do not use it for updates.

### Update over Wi-Fi (OTA)

Once the station runs 1.2.9 or later: dashboard → *Maintenance → Firmware update*, choose
`firmware-wifi.bin`, enter the admin password. Or:

```
curl -u admin:YOUR_ADMIN_PASSWORD -F "firmware=@firmware-wifi.bin" "http://STATION-IP/update?md5=$(md5sum firmware-wifi.bin | cut -c1-32)"
```

## 3. First boot

1. Power the board. It creates its own Wi-Fi hotspot **`Sedgefield-Wind`** with the default password
   **`changeme123`**.
2. Join that hotspot with a phone or laptop and open **http://192.168.4.1** (or http://weather.local).
   Many phones open the dashboard automatically.
3. Tap **Admin sign in** and enter the default admin password **`changeme123`**.
4. **Change the admin password** in *Settings* straight away, and change the hotspot password too.
5. Optional: *Settings → Wi-Fi* → scan or type your phone hotspot / home Wi-Fi (2.4 GHz) → **Connect**, or
   **Save only** to connect later when it is in range. The station then reaches the internet for the forecast
   and time.
6. Check *Live*: the WR-01 status should show data within a few seconds. If it shows no link, check TX→D5,
   RX→D6, GND, and the WR-01 power.
7. Set the site, wind-direction offset and flyability limits in *Settings*.

Forgotten passwords: hold the **FLASH** button (D3) for 6 seconds after boot to restore the defaults.

See [../../docs/README.md](../../docs/README.md) for the full feature and version notes.
