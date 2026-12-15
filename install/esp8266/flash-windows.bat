@echo off
REM Sedgefield Wind - ESP8266 USB flash helper (Windows cmd)
REM Usage:  flash-windows.bat COM5 fresh [wifi|gsm]    first install on a new / erased board
REM         flash-windows.bat COM5 update [wifi|gsm]   firmware-only update (keeps settings + history)
REM Needs Python 3 and esptool:  pip install esptool
setlocal
set PORT=%1
set MODE=%2
set BUILD=%3
if "%PORT%"=="" goto usage
if "%MODE%"=="" set MODE=fresh
if "%BUILD%"=="" set BUILD=wifi
cd /d "%~dp0"

if /i "%MODE%"=="update" (
  echo Firmware-only update on %PORT% using firmware-%BUILD%.bin ...
  python -m esptool --chip esp8266 --port %PORT% --baud 460800 write_flash 0x0 firmware-%BUILD%.bin
  goto end
)
if /i "%MODE%"=="fresh" (
  echo FRESH install on %PORT%: erasing flash, then writing full-flash-fresh-install-%BUILD%-4MB.bin ...
  echo This erases settings and history. Do not use it to update a station that is already running.
  pause
  python -m esptool --chip esp8266 --port %PORT% --baud 460800 erase_flash
  python -m esptool --chip esp8266 --port %PORT% --baud 460800 write_flash 0x0 full-flash-fresh-install-%BUILD%-4MB.bin
  goto end
)
:usage
echo Usage: flash-windows.bat COMx fresh^|update [wifi^|gsm]
:end
endlocal
