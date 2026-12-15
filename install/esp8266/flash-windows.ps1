<#
  Sedgefield Wind - ESP8266 USB flash helper (Windows PowerShell)
  Examples:
    .\flash-windows.ps1 -Port COM5 -Mode fresh  -Build wifi    # new / erased board (erases settings + history)
    .\flash-windows.ps1 -Port COM5 -Mode update -Build gsm     # firmware only, keeps settings + history
  Needs Python 3 and esptool:  pip install esptool
#>
param(
  [Parameter(Mandatory = $true)][string]$Port,
  [ValidateSet('fresh', 'update')][string]$Mode = 'fresh',
  [ValidateSet('wifi', 'gsm')][string]$Build = 'wifi'
)
Set-Location $PSScriptRoot
if ($Mode -eq 'update') {
  Write-Host "Firmware-only update on $Port using firmware-$Build.bin"
  python -m esptool --chip esp8266 --port $Port --baud 460800 write_flash 0x0 "firmware-$Build.bin"
} else {
  Write-Host "FRESH install on ${Port}: this erases settings and history." -ForegroundColor Yellow
  $ans = Read-Host "Type YES to continue"
  if ($ans -ne 'YES') { exit 1 }
  python -m esptool --chip esp8266 --port $Port --baud 460800 erase_flash
  python -m esptool --chip esp8266 --port $Port --baud 460800 write_flash 0x0 "full-flash-fresh-install-$Build-4MB.bin"
}
