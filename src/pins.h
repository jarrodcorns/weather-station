#pragma once
// ---- NodeMCU v2/v3 (ESP-12E/F, CH340/CH9102) pin plan ----
// Avoid boot-strap pins D3(GPIO0), D4(GPIO2), D8(GPIO15) and keep RX/TX (GPIO3/1)
// for the USB serial monitor / flashing.
#define PIN_WR_RX      D5   // GPIO14 <- WR-01 "TX"  (3.3 V TTL out)
#define PIN_WR_TX      D6   // GPIO12 -> WR-01 "RX"  (3.3 V only, not 5 V tolerant)
#define PIN_WR_ALM     D7   // GPIO13 <- WR-01 "ALM" (open drain, optional, uses INPUT_PULLUP)
#define PIN_GSM_RX     D1   // GPIO5  <- modem TXD
#define PIN_GSM_TX     D2   // GPIO4  -> modem RXD
#define PIN_GSM_PWRKEY D0   // GPIO16 -> modem PWRKEY (optional; via NPN if board needs active low)
#define PIN_LED        LED_BUILTIN  // GPIO2 (D4), active low
#define PIN_FLASH_BTN  D3   // GPIO0 'FLASH' button (to GND). Hold 6 s after boot = Wi-Fi/admin reset
