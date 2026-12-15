#!/usr/bin/env bash
# Sedgefield Wind - Raspberry Pi installer (Raspberry Pi OS, 32- or 64-bit).
#   sudo bash rpi/install.sh [--port 8080|80] [--serial /dev/serial0|/dev/ttyUSB0|auto]
# Installs the service "weather-station", enables the UART and disables the serial login console.
set -euo pipefail

PORT=8080
SERIAL=auto
while [ $# -gt 0 ]; do
  case "$1" in
    --port) PORT="$2"; shift 2 ;;
    --serial) SERIAL="$2"; shift 2 ;;
    *) echo "unknown option $1"; exit 1 ;;
  esac
done

if [ "$(id -u)" -ne 0 ]; then echo "Run with sudo: sudo bash rpi/install.sh"; exit 1; fi

SRC="$(cd "$(dirname "$0")/.." && pwd)"
DEST=/opt/weather-station
DATA=/var/lib/weather-station

echo "== Packages"
apt-get update
apt-get install -y python3 python3-venv python3-pip rsync

echo "== User and folders"
id -u weather >/dev/null 2>&1 || useradd --system --home "$DATA" --shell /usr/sbin/nologin weather
usermod -aG dialout weather
mkdir -p "$DEST" "$DATA"
rsync -a --delete --exclude '.git' --exclude 'venv' --exclude 'data' --exclude '__pycache__' "$SRC"/rpi "$SRC"/web "$DEST"/
chown -R weather:weather "$DATA"
chmod 750 "$DATA"

echo "== Python environment"
python3 -m venv "$DEST/rpi/venv"
"$DEST/rpi/venv/bin/pip" install --quiet --upgrade pip
"$DEST/rpi/venv/bin/pip" install --quiet pyserial

echo "== Serial port"
REBOOT_NEEDED=0
CONFIG=/boot/firmware/config.txt; [ -f "$CONFIG" ] || CONFIG=/boot/config.txt
if [ "$SERIAL" = "auto" ] || [ "$SERIAL" = "/dev/serial0" ] || [ "$SERIAL" = "/dev/ttyAMA0" ]; then
  if [ -f "$CONFIG" ] && ! grep -q '^enable_uart=1' "$CONFIG"; then
    echo "enable_uart=1" >> "$CONFIG"; REBOOT_NEEDED=1
  fi
  # Disable the serial login console, keep the UART hardware enabled
  if command -v raspi-config >/dev/null 2>&1; then
    raspi-config nonint do_serial_cons 1 || true
    raspi-config nonint do_serial_hw 0 || true
  fi
  for c in /boot/firmware/cmdline.txt /boot/cmdline.txt; do
    if [ -f "$c" ] && grep -q 'console=serial0' "$c"; then
      sed -i -E 's/console=serial0,[0-9]+ ?//' "$c"; REBOOT_NEEDED=1
    fi
  done
  systemctl disable --now serial-getty@ttyS0.service serial-getty@ttyAMA0.service serial-getty@serial0.service 2>/dev/null || true
fi

echo "== Service"
sed -e "s/^Environment=WS_PORT=.*/Environment=WS_PORT=${PORT}/" \
    -e "s|^Environment=WS_SERIAL=.*|Environment=WS_SERIAL=${SERIAL}|" \
    "$SRC/rpi/weather-station.service" > /etc/systemd/system/weather-station.service
systemctl daemon-reload
systemctl enable weather-station.service
systemctl restart weather-station.service

IP="$(hostname -I 2>/dev/null | awk '{print $1}')"
echo
echo "Done. Dashboard: http://${IP:-<pi-ip>}:${PORT}/   (also http://$(hostname).local:${PORT}/)"
echo "Default admin password: changeme123  -> sign in and change it in Settings."
echo "Logs: journalctl -u weather-station -f"
if [ "$REBOOT_NEEDED" = 1 ]; then echo "Serial settings changed: reboot the Pi (sudo reboot)."; fi
